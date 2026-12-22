// Copyright (c) Microsoft Corporation.
// Licensed under the MIT License.

using Microsoft.Extensions.Options;
using SDAFWebApp.Models;
using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SDAFWebApp.Services
{
    /// <summary>
    /// Routes system custom sizing and naming files to the repository when repository persistence is enabled.
    /// All other app files (workload zone and system templates, VM images, tfvars) always use the storage account.
    /// </summary>
    public class AppFileServiceRouter : ITableStorageService<AppFile>
    {
        private readonly bool _useRepositoryForCustomFiles;
        private readonly ITableStorageService<AppFile> _repositoryService;
        private readonly ITableStorageService<AppFile> _storageService;

        public AppFileServiceRouter(
            IOptions<RepositoryPersistenceSettings> persistenceSettings,
            RepositoryAppFileService repositoryService,
            AppFileService storageService)
        {
            ArgumentNullException.ThrowIfNull(persistenceSettings);
            _useRepositoryForCustomFiles =
                persistenceSettings.Value.GetPersistenceMode() != RepositoryPersistenceMode.StorageOnly;
            _repositoryService = repositoryService ?? throw new ArgumentNullException(nameof(repositoryService));
            _storageService = storageService ?? throw new ArgumentNullException(nameof(storageService));
        }

        public Task<List<AppFile>> GetNAsync(int n) => _storageService.GetNAsync(n);

        public Task<List<AppFile>> GetAllAsync() => _storageService.GetAllAsync();

        public Task<List<AppFile>> GetAllAsync(string partitionKey) => _storageService.GetAllAsync(partitionKey);

        public Task<AppFile> GetByIdAsync(string rowKey, string partitionKey) =>
            Select(rowKey).GetByIdAsync(rowKey, partitionKey);

        public Task<AppFile> GetDefault() => _storageService.GetDefault();

        public Task CreateAsync(AppFile model) => Select(model?.Id).CreateAsync(model);

        public Task UpdateAsync(AppFile model) => Select(model?.Id).UpdateAsync(model);

        public Task DeleteAsync(string rowKey, string partitionKey) =>
            Select(rowKey).DeleteAsync(rowKey, partitionKey);

        public Task CreateTFVarsAsync(AppFile file) => _storageService.CreateTFVarsAsync(file);

        private ITableStorageService<AppFile> Select(string fileId)
        {
            return _useRepositoryForCustomFiles && IsSystemCustomFile(fileId)
                ? _repositoryService
                : _storageService;
        }

        private static bool IsSystemCustomFile(string fileId)
        {
            return IdentifierParser.TryParseAppFile(fileId, out AppFileIdentifier identifier, out _) &&
                (identifier.Kind == AppFileKind.CustomSizes || identifier.Kind == AppFileKind.CustomNaming);
        }
    }
}
