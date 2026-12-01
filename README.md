# 训练记录与热量计算（Training & Nutrition Tracker）

一款可上架 App Store 的 iOS 健康类 App：**训练记录 + 饮食热量追踪**，原生 SwiftUI 开发。

## 这是什么

本仓库是项目的 **框架设计 + 起步骨架**，不是成品 App。所有架构、数据模型、计算公式、
HealthKit 集成与上架要求都已基于真实开源项目核对，可直接据此开工。

## 目录

| 文件 | 内容 |
| --- | --- |
| docs/框架设计文档.md | 完整框架：技术选型、架构、目录结构、数据模型、热量/训练计算逻辑、HealthKit 集成 |
| docs/AppStore上架清单.md | 上架前的合规与配置清单（易被拒的点都在这里） |
| docs/商业化规划.md | 变现策略：免费增值 + 订阅为主，功能分层、中国区定价、抽成与合规红线 |
| 制作流程.md | 开发日志：按轮次记录做了什么、产出文件、关键决策与下一步（含里程碑进度） |
| 项目骨架/ | 可直接拖进 Xcode 工程的 Swift 起始文件（App 入口、Model、HealthKit、计算公式） |

## 技术栈（一句话）

**Swift 6 + SwiftUI + SwiftData + HealthKit**，最低 iOS 17，架构 MVVM（@Observable）。

## 参考的开源仓库（已核对，不要凭空造）

| 仓库 | 借鉴点 |
| --- | --- |
| kein-1/calorieHub | SwiftUI+SwiftData+HealthKit 热量追踪；Food/UserGoals 模型、HealthStore、Onboarding、Dashboard（**本项目主要参考**） |
| ifahimkhan/HIITFit | 训练记录：Exercise/HistoryStore 模型、计时器视图、历史视图 |
| StanfordSpezi/SpeziHealthKit | HealthKit 的生产级封装（async/await API），进阶可替换自写 HealthStore |
| Borisserz/WorkoutTracker | 力量训练 + HealthKit 同步（进阶：CoreML 动作识别） |
| Borisserz/FoodTracker | 饮食 + 宏量营养素 + AI 扫描（进阶） |
| samroman3/Edo | 卡路里计数 App 的 UI/UX |
| lxrkii/NutrionTracker | 最简营养追踪，作为最简实现参考 |
| pointfreeco/swift-composable-architecture | 若后期想上 TCA 架构时的权威参考（MVP 阶段不必用） |

各仓库链接见 docs/框架设计文档.md 的「参考仓库」章节。

## 快速开始

1. 用 Xcode 新建工程：File → New → Project → iOS → App，语言 Swift，勾选 Use SwiftData（若提示）。
2. 把 项目骨架/ 里的文件按目录拖进工程。
3. 在 Xcode 的 Target → Signing & Capabilities 里开启 HealthKit。
4. 按 docs/AppStore上架清单.md 配置 Info.plist 的两个 HealthKit 用途说明。
5. 真机运行（HealthKit 在模拟器上功能受限，热量/步数读取需真机）。

### 没有 Mac？用 GitHub Actions 免费编译

本项目带 `project.yml`（xcodegen 配置）+ `.github/workflows/build.yml`：push 到 GitHub 后，
Actions 会用 Apple 的 macOS runner 自动生成工程并编译，几分钟后在网页上看到 ✅ 或完整报错。

```bash
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git push -u origin main
# 然后打开仓库的 Actions 页看结果
```

注意：编译配置暂用 Swift 5 模式（支持全部已用特性）；Swift 6 严格并发迁移是后续任务。
