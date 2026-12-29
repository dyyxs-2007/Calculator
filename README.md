# Calculator · iOS 原生计算器仿写

> 基于 **Objective-C + UIKit** 纯代码构建的 iOS 计算器应用，支持四则混合运算、多层括号嵌套与负号表达式求值。  
> 借鉴 **AFNetworking 单一对外接口与职责分层** 理念，将界面渲染、词法输入状态机与逆波兰表达式（RPN）解析求值彻底解耦。

![Platform](https://img.shields.io/badge/Platform-iOS%2018.0%2B-2F5D46?style=flat-square)
![Language](https://img.shields.io/badge/Language-Objective--C-8C4A6A?style=flat-square)
![Algorithm](https://img.shields.io/badge/Algorithm-Shunting--Yard%20%2F%20RPN-575046?style=flat-square)
![Layout](https://img.shields.io/badge/Layout-UIKit%20%2B%20Masonry-4A5568?style=flat-square)

---

## 架构设计（三层职责分离）

整个项目围绕清晰的数据流拆分为三个独立模块，每层仅暴露最精简的对外边界：

```text
用户点击按键 (BtnCollectionViewCell)
        │
        ▼
B-Root (Controller / RootView)     ── 负责键盘布局、点击反馈、长数字横向滚动显示
        │  仅调用唯一入口: [engine input:text]
        ▼
C-CalculatorEngine                 ── 有限状态机，校验输入合法性、拼接 Token 数组、自动补全括号
        │  点击 "=" 时交付中缀 Token 数组: [parser outPutWithInput:tokens]
        ▼
D-CalculatorParser                 ── 一元负号归一化 → 调度场算法中缀转后缀 → 栈求值
```

---

## 核心技术亮点

### 1. 有限状态机输入引擎（`CalculatorEngine`）
- 对外仅暴露单一方法 `- (NSString *)input:(NSString *)input;`，内部通过 `CalculatorMode` 枚举追踪前一次输入状态（数字、运算符、小数点、左右括号、负号、归零、求值结果）。
- **智能容错与语法补全**：
  - 禁止非法连续运算符或单数字重复小数点；
  - 支持右括号后直接输入数字时自动补入隐式乘号 `×`；
  - 点击 `=` 时自动补齐未闭合的右括号，并自动去除末尾悬空小数点与多余前导零；
  - 支持逐字符回删（`delete.left`）与 `AC` 清空重置。

### 2. 逆波兰表达式解析器（`Parser`）
- **一元负号识别（`formateNegative:`）**：区分减号 `-` 与位于表达式首部或 `(+ - × ÷ (` 之后的一元负号，归一化为高优先级单目算符 `_`（优先级 3 > 乘除 2 > 加减 1）。
- **中缀转后缀（`meddleToBehind:`）**：基于运算符栈实现标准调度场算法，完整支持任意层级括号嵌套。
- **后缀栈求值与异常兜底（`answerFromFix:`）**：顺序扫描后缀 Token 栈计算结果，对 `INFINITY` / `-INFINITY`（除零）返回「未定义」，对 `NaN` 返回「错误」。

### 3. 长表达式自适应滚动显示（`RootView`）
- 使用 `UIScrollView` 包裹 `UILabel`，每次结果更新后通过 `layoutDisplay` 动态计算 `sizeToFit` 宽度、撑开 `contentSize` 并自动将 `contentOffset` 对齐到最右侧，还原原生计算器超长算式横向平滑滚动的交互体验；短内容仍保持右对齐。

---

## 目录结构

```text
Calculator/
├── Podfile
├── Calculator.xcworkspace
└── Calculator/
    ├── SceneDelegate.{h,m}
    ├── B-Root/
    │   ├── C/
    │   │   └── CalculatorRootViewController.{h,m}  # 键盘数据源、事件转发与历史算式回调
    │   └── V/
    │       ├── RootView.{h,m}                      # 滚动显示区与按键集合视图布局
    │       └── BtnCollectionViewCell.{h,m}         # 圆角按键样式与按压反馈动效
    ├── C-CalculatorEngine/
    │   └── CalculatorEngine.{h,m}                  # 单一入口词法状态机与 Token 构造器
    └── D-CalculatorParser/
        └── Parser.{h,m}                            # 负号处理、中缀转后缀（RPN）与栈求值
```

---

## 运行方式

1. 确保已安装 **Xcode**（Deployment Target 为 iOS 18.6）与 **CocoaPods**。
2. 如需重新安装依赖，在项目根目录执行：
   ```bash
   pod install
   ```
3. 使用 Xcode 打开 **`Calculator.xcworkspace`**（请勿打开 `.xcodeproj`），选择 iOS 18+ 模拟器按 `Cmd + R` 运行。

---

<sub>Early iOS Architecture & Algorithm Practice · by [@dyyxs-2007](https://github.com/dyyxs-2007)</sub>
