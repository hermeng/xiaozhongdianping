# 小众点评

**小众点评**是一个本地优先的 iPhone 私人美食记录 App，用来记录自己吃过什么、在哪家店吃、花了多少钱、体验如何，以及下次不知道吃什么时从历史记录里随机给自己一个灵感。

> 这不是一个公开点评平台，而是属于自己的私人美食备忘录。

## 功能特性

- **拍照记录**
  - 从首页点击「拍照记录」后进入记录页，并自动尝试打开相机。
  - 适合刚吃完马上记录。

- **文字记录**
  - 从首页点击「文字记录」后直接进入表单。
  - 适合补录之前吃过的东西。

- **食物记录表单**
  - 食物名称
  - 店铺名称
  - 价格
  - 个人评价 / 备注
  - 1 到 5 星评分，评分为必选项
  - 可选照片

- **搜索**
  - 支持通过食物名称、店铺名称、备注内容搜索历史记录。

- **店铺聚合**
  - 自动按照店铺名称汇总。
  - 显示每家店吃过几次、平均评分。
  - 可进入店铺详情查看该店的所有记录。

- **随机推荐**
  - 首页点击「随机一个」，从历史记录里随机抽取一个吃过的东西。
  - 适合不知道吃什么时快速获得灵感。

- **本地存储**
  - 记录数据保存在 App 本地 JSON 文件中。
  - 图片保存在 App Documents 目录下。
  - 不需要登录，不依赖后端服务。

## 项目截图

当前暂未添加截图。后续可以在这里放置首页、记录页、搜索页和店铺页截图。

```text
README.md
Assets.xcassets/
ContentView.swift
FoodRecord.swift
FoodRecordFormView.swift
FoodRecordStore.swift
ImagePicker.swift
RecordRowView.swift
SearchView.swift
ShopsView.swift
XiaoZhongDianPingApp.swift
XiaoZhongDianPing.xcodeproj/
```

## 技术栈

- Swift
- SwiftUI
- UIKit `UIImagePickerController`
- 本地 JSON 持久化
- Xcode iOS App Project

## 项目结构

```text
xiaozhongdianping/
├── XiaoZhongDianPing.xcodeproj/      # Xcode 工程
├── XiaoZhongDianPingApp.swift        # App 入口
├── ContentView.swift                 # 首页、拍照记录/文字记录入口、随机推荐入口
├── FoodRecord.swift                  # 食物记录数据模型
├── FoodRecordStore.swift             # 本地数据读写、搜索、店铺聚合、随机推荐
├── FoodRecordFormView.swift          # 新建记录表单、星级评分、保存校验
├── ImagePicker.swift                 # 相机/相册选择器封装
├── RecordRowView.swift               # 食物记录列表行组件
├── SearchView.swift                  # 搜索页面
├── ShopsView.swift                   # 店铺聚合页面和店铺详情
├── Assets.xcassets/                  # App 资源
└── README.md
```

## 关键代码位置

### 首页入口

拍照记录和文字记录入口位于：

```text
ContentView.swift
```

主要逻辑：

- 「拍照记录」按钮会打开：

```swift
FoodRecordFormView(startMode: .camera)
```

- 「文字记录」按钮会打开：

```swift
FoodRecordFormView(startMode: .text)
```

### 记录表单

记录表单位于：

```text
FoodRecordFormView.swift
```

这里负责：

- 填写食物名称、店铺名称、价格和备注
- 选择 1 到 5 星评分
- 拍照或从相册选择图片
- 保存前校验食物名称和评分
- 调用 `FoodRecordStore.addRecord(...)` 保存记录

### 数据存储

数据存储逻辑位于：

```text
FoodRecordStore.swift
```

这里负责：

- 加载本地 JSON 数据
- 保存本地 JSON 数据
- 保存图片到 Documents 目录
- 根据记录读取图片
- 搜索记录
- 生成店铺聚合结果
- 随机抽取一条记录

## 运行项目

### 方式一：使用 Xcode

打开项目：

```bash
open XiaoZhongDianPing.xcodeproj
```

然后在 Xcode 中选择一个 iPhone 模拟器，点击运行。

### 方式二：使用命令行构建

在项目目录下执行：

```bash
xcodebuild \
  -project XiaoZhongDianPing.xcodeproj \
  -scheme XiaoZhongDianPing \
  -destination 'generic/platform=iOS Simulator' \
  build
```

如果想指定某个模拟器，例如 iPhone 16：

```bash
xcodebuild \
  -project XiaoZhongDianPing.xcodeproj \
  -scheme XiaoZhongDianPing \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build
```

如果本机没有对应模拟器，可以先查看可用目标：

```bash
xcodebuild -project XiaoZhongDianPing.xcodeproj -scheme XiaoZhongDianPing -showdestinations
```

## 权限说明

App 使用相机和相册时会请求系统权限：

- `NSCameraUsageDescription`
  - 用于拍摄食物照片。

- `NSPhotoLibraryUsageDescription`
  - 用于从相册选择食物照片。

注意：iOS 模拟器通常不支持真实相机，拍照功能建议在真机上测试。模拟器中可以使用文字记录，或通过相册选择图片。

## 本地数据说明

当前版本不使用服务器，也不上传任何数据。

- 记录数据保存为 JSON 文件。
- 图片保存为 JPEG 文件。
- 数据仅保存在当前设备的 App 沙盒中。

如果删除 App，系统也会删除对应的本地数据。

## GitHub 推送参考

初始化后可以按下面方式提交并推送：

```bash
cd /Users/shawnyin/Projects/huoshan/xiaozhongdianping

git add .
git commit -m "Initial XiaoZhongDianPing iOS app"
git branch -M main
git remote add origin git@github.com:<你的用户名>/xiaozhongdianping.git
git push -u origin main
```

如果使用 HTTPS：

```bash
git remote add origin https://github.com/<你的用户名>/xiaozhongdianping.git
```

## 后续可改进方向

- 增加编辑和删除记录功能
- 增加标签，例如早餐、午餐、晚餐、甜品、咖啡
- 随机推荐时支持只推荐 4 星以上
- 支持按价格区间筛选
- 增加 iCloud 同步
- 增加导出 CSV / JSON
- 增加首页统计，例如本月吃过几家店、最高评分食物
- 设计正式 App Icon

## 许可

当前项目尚未指定 License。若计划公开发布，可以后续补充 MIT License 或其他开源协议。
