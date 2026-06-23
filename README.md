# 小众点评

一个本地优先的 iPhone 私人美食记录 App MVP。

## 功能

- 首页拍照记录或文字记录吃过的东西
- 记录食物名、店铺名、价格、个人评价和必选 1-5 星评分
- 本地 JSON 持久化，图片保存到 App Documents 目录
- 按食物名、店铺名、备注搜索
- 按店铺聚合，显示次数和平均评分
- 首页随机推荐一个历史记录

## 运行

```bash
xcodebuild -project XiaoZhongDianPing.xcodeproj -scheme XiaoZhongDianPing -destination 'platform=iOS Simulator,name=iPhone 16' build
```

也可以用 Xcode 打开 `XiaoZhongDianPing.xcodeproj` 后选择模拟器运行。
