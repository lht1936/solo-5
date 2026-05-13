import Foundation
import Combine

class DiskManager: ObservableObject {
    @Published var currentPath: URL
    @Published var items: [FileItem] = []
    @Published var isLoading: Bool = false
    @Published var sortOrder: SortOrder = .sizeDescending
    
    private var fileManager = FileManager.default
    
    enum SortOrder {
        case sizeAscending, sizeDescending
        case nameAscending, nameDescending
    }
    
    init() {
        self.currentPath = fileManager.homeDirectoryForCurrentUser
        loadContents()
    }
    
    func loadContents() {
        isLoading = true
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            var fileItems: [FileItem] = []
            
            do {
                let contents = try self.fileManager.contentsOfDirectory(
                    at: self.currentPath,
                    includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .totalFileSizeKey],
                    options: [.skipsHiddenFiles]
                )
                
                for url in contents {
                    let item = FileItem(
                        url: url,
                        name: url.lastPathComponent,
                        isDirectory: (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false,
                        size: self.calculateSize(for: url)
                    )
                    fileItems.append(item)
                }
                
                DispatchQueue.main.async {
                    self.items = fileItems
                    self.sortItems()
                    self.isLoading = false
                }
            } catch {
                DispatchQueue.main.async {
                    self.items = []
                    self.isLoading = false
                }
            }
        }
    }
    
    private func calculateSize(for url: URL) -> Int64 {
        let resourceKeys: Set<URLResourceKey> = [.isDirectoryKey, .fileSizeKey, .totalFileSizeKey]
        
        guard let values = try? url.resourceValues(forKeys: resourceKeys) else {
            return 0
        }
        
        if values.isDirectory == true {
            return calculateDirectorySize(url: url)
        } else {
            return Int64(values.fileSize ?? 0)
        }
    }
    
    private func calculateDirectorySize(url: URL) -> Int64 {
        var totalSize: Int64 = 0
        let fileManager = FileManager.default
        
        guard let enumerator = fileManager.enumerator(
            at: url,
            includingPropertiesForKeys: [.fileSizeKey, .isDirectoryKey],
            options: [.skipsHiddenFiles, .skipsPackageDescendants]
        ) else {
            return 0
        }
        
        var count = 0
        for case let fileURL as URL in enumerator {
            count += 1
            if count > 10000 {
                break
            }
            
            guard let values = try? fileURL.resourceValues(forKeys: [.fileSizeKey, .isDirectoryKey]) else {
                continue
            }
            
            if values.isDirectory == false {
                totalSize += Int64(values.fileSize ?? 0)
            }
        }
        
        return totalSize
    }
    
    func navigate(to url: URL) {
        currentPath = url
        loadContents()
    }
    
    func navigateUp() {
        let parent = currentPath.deletingLastPathComponent()
        if parent.path != currentPath.path {
            currentPath = parent
            loadContents()
        }
    }
    
    func sortItems() {
        switch sortOrder {
        case .sizeAscending:
            items.sort { $0.size < $1.size }
        case .sizeDescending:
            items.sort { $0.size > $1.size }
        case .nameAscending:
            items.sort { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        case .nameDescending:
            items.sort { $0.name.localizedStandardCompare($1.name) == .orderedDescending }
        }
    }
    
    func setSortOrder(_ order: SortOrder) {
        sortOrder = order
        sortItems()
    }
}

struct FileItem: Identifiable {
    let id = UUID()
    let url: URL
    let name: String
    let isDirectory: Bool
    let size: Int64
    
    var formattedSize: String {
        ByteCountFormatter.string(fromByteCount: size, countStyle: .file)
    }
}
