# TrackJournal — iOS App Project Specification

> **目的（Purpose）**
> 本文档供 CLI Agent / AI 编程助手阅读，提供足够的背景、设计决策和技术细节，使其能够直接着手编写代码，无需额外询问。

---

## 1. 项目背景

用户在手机上发现一款行程轨迹记录应用（应用名未知），其核心 UI 为：

- 顶部展示总里程、轨迹条数、平均/最短/最长距离等统计数据
- 主体为 5 列网格，每格显示一条 GPS 轨迹在地图上的**彩色缩略路线图**（非地图截图，而是将 GPS 坐标归一化后用线条绘制的抽象路径）
- 底部 Tab Bar 含：记录、历史、热力图、设置

用户希望用 **SwiftUI** 复刻这款应用的核心功能，在本地 iPhone 或模拟器上运行，**不发布 App Store**。

---

## 2. 技术栈与环境

| 项目 | 选择 |
|------|------|
| 语言 | Swift 6 |
| UI 框架 | SwiftUI |
| IDE | Xcode 26（beta，对应 iOS 26） |
| 运行目标 | iPhone 模拟器 / 本地真机（免费 Apple ID，7天证书） |
| 第三方依赖 | **无**（仅用 Apple 原生框架） |
| 地图 | 不使用 MapKit 渲染地图，只用 SwiftUI `Canvas` 绘制坐标路径 |
| 数据格式 | GPX 文件（`.gpx`），XML 格式 |

---

## 3. 文件结构

```
TrackJournal/
├── TrackJournalApp.swift          # @main App 入口
├── ContentView.swift              # 根视图，嵌入 TabView
│
├── Models/
│   ├── Track.swift                # 轨迹数据模型
│   └── GPXParser.swift            # XMLParser 解析 .gpx 文件
│
├── Views/
│   ├── JournalView.swift          # "历史" Tab 主页面
│   ├── TrackThumbnail.swift       # 单条轨迹的缩略线条图
│   └── StatisticsView.swift       # 顶部统计区域（总里程、条数等）
│
├── Resources/
│   └── SampleTracks/              # 开发用测试 .gpx 文件
│
└── Preview Content/
    └── Preview Assets.xcassets
```

> **注意**：Xcode 中通过 New Group 创建文件夹，所有新文件必须勾选 **Add to target: TrackJournal**。

---

## 4. 数据模型

### 4.1 Track.swift

```swift
import CoreLocation

struct Track: Identifiable {
    let id: UUID
    let name: String
    let date: Date
    let coordinates: [CLLocationCoordinate2D]  // 按顺序排列的 GPS 坐标点

    // 计算属性
    var distanceKm: Double  // 轨迹总距离，单位公里
}
```

**说明：**
- `coordinates` 从 GPX 文件的 `<trkpt lat="..." lon="...">` 节点解析而来
- `distanceKm` 通过相邻坐标点的 Haversine 公式计算，或使用 `CLLocation.distance(from:)`

### 4.2 GPX 文件结构（标准格式）

```xml
<?xml version="1.0" encoding="UTF-8"?>
<gpx version="1.1" creator="...">
  <trk>
    <name>My Track</name>
    <trkseg>
      <trkpt lat="35.6895" lon="139.6917">
        <ele>40.0</ele>
        <time>2024-01-01T10:00:00Z</time>
      </trkpt>
      <!-- 更多坐标点 -->
    </trkseg>
  </trk>
</gpx>
```

### 4.3 GPXParser.swift

使用 Apple 原生 `XMLParser`（SAX 解析器）：

- 监听 `<trkpt>` 元素的 `lat` / `lon` 属性
- 监听 `<name>` 元素的文本内容
- 监听 `<time>` 元素获取时间（取第一个 trkpt 的时间作为轨迹日期）
- 解析完成后返回 `Track` 对象

---

## 5. 核心视图

### 5.1 TrackThumbnail.swift（最核心）

**功能**：将一条轨迹的 GPS 坐标数组，归一化绘制为彩色线条缩略图。

**实现逻辑：**

```swift
// 伪代码
struct TrackThumbnail: View {
    let coordinates: [CLLocationCoordinate2D]
    let color: Color

    var body: some View {
        Canvas { context, size in
            // 1. 找坐标边界 (minLat, maxLat, minLon, maxLon)
            // 2. 将每个坐标归一化到 [0, size.width] x [0, size.height]
            //    注意：纬度轴需要翻转（latitude 越大 y 越小）
            // 3. 用 Path 连线
            // 4. context.stroke(path, with: .color(color), lineWidth: 2)
        }
        .frame(width: 70, height: 70)
        // 背景透明，不加地图底图
    }
}
```

**边界情况处理：**
- 坐标少于 2 个：返回空 Path
- 所有坐标相同（minLat == maxLat 或 minLon == maxLon）：居中绘制一个点，避免除零错误
- 保持路径比例：可选择用 `padding` 让路径不贴边

### 5.2 JournalView.swift

**功能**：主列表页，对应截图中的"历史"Tab。

**布局：**
```
ScrollView (垂直)
├── StatisticsView        ← 顶部统计
└── LazyVGrid(5列)        ← 轨迹缩略图网格
    └── TrackThumbnail × N
```

**颜色分配**：为每条轨迹分配不同颜色，循环使用预设颜色数组：
```swift
let palette: [Color] = [.red, .orange, .yellow, .green, .teal, .blue, .purple, .pink]
// 使用 index % palette.count 分配颜色
```

### 5.3 StatisticsView.swift

**显示内容（对应截图）：**
- 大号字体：总距离（`13298 KM`）
- 小字：`190 tracks`
- 小字：`Avg: 70.0 km  Min: 0.1 km  Max: 1560.9 km`
- 标题：`Journal`，副标题：`190 ACTIVITIES RECORDED`

**数据来源**：从 `[Track]` 数组计算而来，传入该 View。

### 5.4 ContentView.swift（TabView）

```swift
TabView {
    JournalView()
        .tabItem { Label("历史", systemImage: "clock.arrow.circlepath") }
    // 其他 Tab 暂时为空占位
    Text("记录")
        .tabItem { Label("记录", systemImage: "location.fill") }
    Text("热力图")
        .tabItem { Label("热力图", systemImage: "map.fill") }···
    Text("设置")
        .tabItem { Label("设置", systemImage: "gear") }
}
```

---

## 6. 开发阶段规划

### Phase 1（MVP，先跑起来）
- [ ] `Track.swift` 模型，含假数据（硬编码 5-10 条坐标数组）
- [ ] `TrackThumbnail.swift` Canvas 绘制
- [ ] `JournalView.swift` LazyVGrid 展示
- [ ] `StatisticsView.swift` 顶部统计

### Phase 2（真实数据）
- [ ] `GPXParser.swift` 解析本地 .gpx 文件
- [ ] 将 .gpx 文件放入 app bundle，启动时加载
- [ ] 距离计算（`CLLocation.distance(from:)`）

### Phase 3（可选增强）
- [ ] 点击缩略图进入详情页（显示完整路线 + 距离/时间）
- [ ] 从 Files.app 导入 .gpx 文件
- [ ] 热力图 Tab（用 MapKit overlay 实现）
- [ ] 数据持久化（UserDefaults 或 SwiftData）

---

## 7. 关键技术决策与原因

| 决策 | 原因 |
|------|------|
| 用 `Canvas` 而非 `MapKit` 绘制缩略图 | 更轻量，风格统一，与原应用效果一致 |
| 用 `XMLParser`（SAX）而非第三方 GPX 库 | 无依赖，GPX 格式简单，自己解析够用 |
| 用 `LazyVGrid` 而非 `Grid` | 懒加载，轨迹多时性能更好 |
| 不使用 Core Data | 初期简单，直接从 bundle 读取文件即可 |
| 5 列网格 | 与截图一致 |
| 免费 Apple ID 本地运行 | 无需 $99/年开发者账号 |

---

## 8. 假数据示例（Phase 1 用）

以下是可直接用于开发的假坐标数组（模拟日本关东地区的路线）：

```swift
// 示例轨迹1：东京市区路线
let sampleCoords1: [CLLocationCoordinate2D] = [
    CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503),
    CLLocationCoordinate2D(latitude: 35.6892, longitude: 139.6917),
    CLLocationCoordinate2D(latitude: 35.7100, longitude: 139.8107),
]

// 示例轨迹2：长途路线（模拟高速）
let sampleCoords2: [CLLocationCoordinate2D] = [
    CLLocationCoordinate2D(latitude: 35.6762, longitude: 139.6503),
    CLLocationCoordinate2D(latitude: 35.4437, longitude: 139.6380),
    CLLocationCoordinate2D(latitude: 35.1000, longitude: 136.9000),
]
```

---

## 9. 参考截图描述

原始截图（`IMG_2745.PNG`）关键信息：

- App 名称区域显示 **"Journal"**（斜体大字）
- 副标题：**"190 ACTIVITIES RECORDED"**
- 统计行：总计 **13,298 km**，190 tracks，Avg 70.0 km，Min 0.1 km，Max 1,560.9 km
- 网格：**5列**，每格约 **70×70pt** 的线条缩略图
- 每条轨迹颜色不同，彩虹色系循环
- 背景色：浅灰白（系统背景色）
- 底部 Tab Bar（中文标签）：记录 | 历史（选中）| 热力图 | 设置
- 轨迹形状多样：有折线形、弧线形、Y字形、直线形等，反映实际路线形态

---

## 10. 给 Agent 的编码指令

**请按以下顺序生成代码文件：**

1. `Models/Track.swift` — 数据模型 + 5条以上假数据（静态 `let sampleTracks: [Track]`）
2. `Views/TrackThumbnail.swift` — Canvas 绘制，接受 `coordinates` 和 `color` 参数
3. `Views/StatisticsView.swift` — 接受 `tracks: [Track]` 计算并展示统计
4. `Views/JournalView.swift` — LazyVGrid 5列 + StatisticsView
5. `ContentView.swift` — TabView 容器
6. `TrackJournalApp.swift` — @main 入口
7. `Models/GPXParser.swift` — XMLParser 实现（Phase 2）

**每个文件需要：**
- 完整可编译的 Swift 代码
- 文件顶部注释说明用途
- `#Preview` macro 供 Xcode Canvas 预览

**编译目标：** iOS 18+，Swift 6，SwiftUI，Xcode 26

---

*文档版本：1.0 | 生成日期：2026-05-02*