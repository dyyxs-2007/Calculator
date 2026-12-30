# Calculator · iOS 原生计算器仿写

> 基于 **Objective-C** 与 **UIKit** 纯代码编写的 iOS 计算器，支持四则混合运算、多层括号嵌套与负号表达式求值。

![Platform](https://img.shields.io/badge/Platform-iOS%2018.0%2B-2F5D46?style=flat-square)
![Language](https://img.shields.io/badge/Language-Objective--C-8C4A6A?style=flat-square)
![Deps](https://img.shields.io/badge/Deps-Masonry%20%7C%20CocoaPods-575046?style=flat-square)

---

## 设计思路

项目按界面交互、输入处理和表达式求值拆分为三层，每层职责清晰、对外接口精简：

- **界面层（`B-Root`）**：负责键盘网格布局、按键点击反馈，以及长算式与大数字的横向平滑滚动显示。
- **输入引擎（`C-CalculatorEngine`）**：通过状态机管理输入合法性，支持括号自动补全、隐式乘法、逐位删除与非法重复输入拦截。
- **解析器（`D-CalculatorParser`）**：处理一元负号后将中缀表达式转为逆波兰表达式（RPN）并栈求值，同时对除零等异常情况做容错提示。

## 目录结构

```text
Calculator/
├── Podfile
├── Calculator.xcworkspace
└── Calculator/
    ├── SceneDelegate.{h,m}
    ├── B-Root/                    # 页面控制器、滚动显示区与按键集合视图
    ├── C-CalculatorEngine/        # 输入状态机与 Token 拼接
    └── D-CalculatorParser/        # 中缀转后缀（RPN）与表达式求值
```

## 运行方式

1. 需要 **Xcode**（iOS 18+ SDK）与 **CocoaPods**。
2. 如需重新安装依赖，在项目根目录执行 `pod install`。
3. 使用 Xcode 打开 **`Calculator.xcworkspace`**，选择模拟器后 `Cmd + R` 运行。

---

<sub>Early iOS Practice · by [@dyyxs-2007](https://github.com/dyyxs-2007)</sub>
