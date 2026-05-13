import SwiftUI

struct ContentView: View {
    @StateObject private var diskManager = DiskManager()
    @StateObject private var networkManager = NetworkManager()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            DiskBrowserView(diskManager: diskManager)
                .tabItem {
                    Label("磁盘空间", systemImage: "internaldrive")
                }
                .tag(0)
            
            NetworkMonitorView(networkManager: networkManager)
                .tabItem {
                    Label("网络流量", systemImage: "network")
                }
                .tag(1)
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
    }
}

struct DiskBrowserView: View {
    @ObservedObject var diskManager: DiskManager
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Button(action: {
                    diskManager.navigateUp()
                }) {
                    Image(systemName: "arrow.up")
                        .frame(width: 30, height: 30)
                }
                .disabled(diskManager.currentPath.path == "/")
                
                Text(diskManager.currentPath.path)
                    .font(.headline)
                    .lineLimit(1)
                    .truncationMode(.middle)
                
                Spacer()
                
                Menu {
                    Button("按大小降序") {
                        diskManager.setSortOrder(.sizeDescending)
                    }
                    Button("按大小升序") {
                        diskManager.setSortOrder(.sizeAscending)
                    }
                    Button("按名称降序") {
                        diskManager.setSortOrder(.nameDescending)
                    }
                    Button("按名称升序") {
                        diskManager.setSortOrder(.nameAscending)
                    }
                } label: {
                    Label("排序", systemImage: "arrow.up.arrow.down")
                }
                .menuStyle(.borderedButton)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            if diskManager.isLoading {
                ProgressView("正在计算大小...")
                    .frame(maxHeight: .infinity)
            } else {
                List(diskManager.items) { item in
                    FileItemRow(item: item)
                        .onTapGesture {
                            if item.isDirectory {
                                diskManager.navigate(to: item.url)
                            }
                        }
                }
                .listStyle(.plain)
            }
        }
    }
}

struct FileItemRow: View {
    let item: FileItem
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.isDirectory ? "folder.fill" : "doc.fill")
                .foregroundColor(item.isDirectory ? .blue : .gray)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.name)
                    .font(.body)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text(item.formattedSize)
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if item.isDirectory {
                        Text("目录")
                            .font(.caption)
                            .foregroundColor(.blue)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(4)
                    }
                }
            }
            
            Spacer()
            
            if item.isDirectory {
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(.caption)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
        .hoverEffect(.highlight)
    }
}

struct NetworkMonitorView: View {
    @ObservedObject var networkManager: NetworkManager
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("网络流量监控")
                    .font(.headline)
                
                Spacer()
                
                HStack(spacing: 16) {
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.down")
                                .foregroundColor(.green)
                            Text("下载")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        HStack(spacing: 4) {
                            Image(systemName: "arrow.up")
                                .foregroundColor(.blue)
                            Text("上传")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                
                Menu {
                    Button("按总流量降序") {
                        networkManager.setSortOrder(.totalBytesDescending)
                    }
                    Button("按总流量升序") {
                        networkManager.setSortOrder(.totalBytesAscending)
                    }
                    Button("按下载速率降序") {
                        networkManager.setSortOrder(.downloadRateDescending)
                    }
                    Button("按下载速率升序") {
                        networkManager.setSortOrder(.downloadRateAscending)
                    }
                    Button("按上传速率降序") {
                        networkManager.setSortOrder(.uploadRateDescending)
                    }
                    Button("按上传速率升序") {
                        networkManager.setSortOrder(.uploadRateAscending)
                    }
                    Button("按名称降序") {
                        networkManager.setSortOrder(.nameDescending)
                    }
                    Button("按名称升序") {
                        networkManager.setSortOrder(.nameAscending)
                    }
                } label: {
                    Label("排序", systemImage: "arrow.up.arrow.down")
                }
                .menuStyle(.borderedButton)
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            
            List(networkManager.processes) { process in
                NetworkProcessRow(process: process)
            }
            .listStyle(.plain)
        }
    }
}

struct NetworkProcessRow: View {
    let process: NetworkProcess
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: process.icon)
                .font(.title2)
                .foregroundColor(.accentColor)
                .frame(width: 30)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(process.name)
                    .font(.body)
                    .lineLimit(1)
                
                HStack(spacing: 8) {
                    Text("PID: \(process.pid)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text(process.formattedTotalBytes)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 4)
                        .padding(.vertical, 1)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(4)
                }
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                HStack(spacing: 4) {
                    Image(systemName: "arrow.down")
                        .foregroundColor(.green)
                        .font(.caption)
                    Text(process.formattedDownloadRate)
                        .font(.caption)
                        .foregroundColor(.green)
                }
                
                HStack(spacing: 4) {
                    Image(systemName: "arrow.up")
                        .foregroundColor(.blue)
                        .font(.caption)
                    Text(process.formattedUploadRate)
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            .frame(width: 120, alignment: .trailing)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
    }
}

#Preview {
    ContentView()
}
