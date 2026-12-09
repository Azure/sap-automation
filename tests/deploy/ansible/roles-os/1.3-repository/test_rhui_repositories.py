# Copyright (c) Microsoft Corporation.
# Licensed under the MIT License.

from pathlib import Path

import pytest
import yaml
from ansible.parsing.dataloader import DataLoader
from ansible.template import Templar

ROOT = Path(__file__).resolve().parents[5]
PREPARATION = ROOT / ("deploy/ansible/roles-os/1.3-repository/tasks/1.3.0-preparation-RedHat.yaml")
DISCOVERY = yaml.safe_load(PREPARATION.read_text())[0]["block"][0]
SELECTION = DISCOVERY["block"][1]
CONFIGURATION = DISCOVERY["block"][2]


def repository_output(channel="-e4s", major="9", architecture="x86_64", ha=True):
    components = ["baseos", "appstream"]
    if ha:
        components.append("highavailability")
    repositories = [
        f"rhel-{major}-for-{architecture}-{component}{channel}-rhui-rpms"
        for component in components
    ]
    output = "repo id repo name status\nrhui-microsoft-azure-rhel9-sap-ha Client enabled\n"
    for repository in repositories:
        output += f"{repository} Binary repository disabled\n"
        output += f"{repository.replace('-rpms', '-debug-rpms')} Debug disabled\n"
        output += f"{repository.replace('-rpms', '-source-rpms')} Source disabled\n"
    return output, repositories


def selected_repositories(output, major="9", architecture="x86_64"):
    variables = {
        "ansible_distribution": "RedHat",
        "ansible_distribution_major_version": major,
        "ansible_architecture": architecture,
        "rhui_repository_inventory": {"stdout": output},
        **SELECTION["vars"],
    }
    templar = Templar(loader=DataLoader(), variables=variables)
    variables.update(
        {
            name: templar.template(expression)
            for name, expression in SELECTION["ansible.builtin.set_fact"].items()
        }
    )
    return variables


def evaluate(expression, variables):
    return Templar(loader=DataLoader(), variables=variables).template("{{ " + expression + " }}")


@pytest.mark.parametrize(
    "channel,major,architecture",
    [
        ("-e4s", "9", "x86_64"),
        ("-eus", "8", "x86_64"),
        ("", "9", "x86_64"),
        ("-e4s", "10", "x86_64"),
        ("-e4s", "9", "aarch64"),
    ],
)
def test_selects_disabled_binary_repositories_without_debug_or_source(channel, major, architecture):
    output, expected = repository_output(channel, major, architecture)
    variables = selected_repositories(output, major, architecture)

    assert variables["rhui_repository_ids"] == expected
    assert evaluate(CONFIGURATION["when"], variables)
    assert all(
        evaluate(condition, variables)
        for condition in CONFIGURATION["block"][0]["ansible.builtin.assert"]["that"]
    )


def test_non_ha_rhui_image_does_not_invent_an_ha_repository():
    output, expected = repository_output(ha=False)
    variables = selected_repositories(output)

    assert variables["rhui_repository_ids"] == expected
    assert all(
        evaluate(condition, variables)
        for condition in CONFIGURATION["block"][0]["ansible.builtin.assert"]["that"]
    )


def test_rhsm_repositories_are_left_unchanged():
    output = "\n".join(
        f"rhel-9-for-x86_64-{component}-rpms Repository disabled"
        for component in ["baseos", "appstream", "highavailability"]
    )
    variables = selected_repositories(output)

    assert variables["rhui_repository_ids"] == []
    assert not evaluate(CONFIGURATION["when"], variables)


@pytest.mark.parametrize("distribution", ["OracleLinux", "Rocky"])
def test_other_redhat_family_distributions_skip_discovery(distribution):
    variables = {
        "ansible_distribution": distribution,
        "ansible_distribution_major_version": "9",
    }

    assert not all(evaluate(condition, variables) for condition in DISCOVERY["when"])


@pytest.mark.parametrize("invalid", ["missing-baseos", "mixed-channels", "client-only"])
def test_invalid_rhui_configuration_fails_before_enabling_repositories(invalid):
    output, _ = repository_output()
    if invalid == "missing-baseos":
        output = "\n".join(line for line in output.splitlines() if "-baseos-" not in line)
    elif invalid == "mixed-channels":
        output = output.replace("highavailability-e4s", "highavailability-eus")
    else:
        output = "rhui-microsoft-azure-rhel9-sap-ha Client enabled"
    variables = selected_repositories(output)

    assert evaluate(CONFIGURATION["when"], variables)
    assert not all(
        evaluate(condition, variables)
        for condition in CONFIGURATION["block"][0]["ansible.builtin.assert"]["that"]
    )
