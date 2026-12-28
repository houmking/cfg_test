# cfg_test

[![Repository size](https://img.shields.io/github/repo-size/houmking/cfg_test)](https://github.com/houmking/cfg_test)
[![License: MITNC-1.0](https://img.shields.io/badge/License-MITNC--1.0-red.svg)](LICENSE)

使用 Flex 和 GNU Bison 实现的两个上下文无关文法（Context-Free Grammar，CFG）示例，主要用于学习编译原理中的词法分析、语法分析和语义动作。

## 项目简介

上下文无关文法可以表示为四元组 G = (V, Σ, P, S)：

- V：非终结符集合；
- Σ：终结符集合；
- P：产生式集合，每条产生式形如 A → α；
- S：开始符号。

Flex 根据词法规则将输入转换为 Token，Bison 根据文法规则分析 Token 序列。Bison 的语义动作还可以在识别出某个产生式时计算值或执行其他操作。

```mermaid
flowchart LR
    A[输入文本] --> B[Flex 词法分析]
    B -->|Token| C[Bison 语法分析]
    C --> D[语义动作 / 结果]
```

## 目录结构

```text
cfg_test/
├── if_else/
│   ├── flex.l          # 独立词法分析测试
│   ├── flex2.l         # 与 Bison 配合的词法规则
│   ├── bison.y         # if/else 文法
│   └── Makefile
├── sample_calculator/
│   ├── flex.l          # 独立词法分析测试
│   ├── flex2.l         # 与 Bison 配合的词法规则
│   ├── bison.y         # 算术表达式文法及求值
│   └── Makefile
├── test.sh             # 回归测试
├── LICENSE
└── README.md
```

## 编译与运行

需要 C 编译器、GNU Make、Flex 和 GNU Bison（3.x）。

以 Debian / Ubuntu 为例：

```bash
sudo apt install build-essential flex bison
git clone https://github.com/houmking/cfg_test.git
cd cfg_test
make -C if_else
make -C sample_calculator
```

构建时，Bison 将 `bison.y` 转换为 `bison.tab.c` 和 `bison.tab.h`，Flex 将 `flex2.l` 转换为 `lex.yy.c`，再由 C 编译器生成可执行程序。

### 1. sample_calculator

支持非负十进制整数、加法、乘法及括号，不支持减法、除法、小数或负数。

```bash
./sample_calculator/sample_calculator
```

交互示例：

```text
2+3*4
=14
(2+3)*4
=20
(1+2)*(3+4)
=21
```

核心文法（省略语义动作）：

```text
exp    → factor | exp ADD factor
factor → term   | factor MUL term
term   → NUMBER | OP exp CP
```

文法通过 `exp`、`factor`、`term` 的层级区分加法、乘法与括号，实现运算符优先级和左结合；无需额外声明运算符优先级。计算结果限制在 C 语言 `int` 的非负范围内，输入超出范围或计算溢出时会报错。

### 2. if_else

验证简化的 if/else 语句是否符合文法。这里的普通语句表示为一个仅由英文字母组成的单词；它是语法分析示例，不是完整的 C 语言 if 语句解释器，也不计算条件的真假。

```bash
./if_else/if_else
```

交互示例：

```text
hello
true
if hello else world
true
if if hello else world
true
if if hello else world else bye
true
```

`true` 表示该行通过语法分析。允许一行输入多个顶层语句，但每个 if 或 else 分支只能包含一条语句（可以嵌套），暂不支持花括号语句块。

为解决经典的 dangling else（悬空 else）问题，文法将语句划分为两类：

```text
statement → matched | unmatched

matched   → SENTENCE
          | IF matched ELSE matched

unmatched → IF statement
          | IF matched ELSE unmatched
```

`matched` 表示该语句中没有尚待匹配的 if，`unmatched` 表示仍存在可以匹配 else 的 if，因此 else 总是与最近的、尚未匹配的 if 结合。

### 3. 独立词法分析

每个示例保留了单独测试 Flex 的 `flex.l`，不需要运行 Bison：

```bash
make -C if_else lexer_test
make -C sample_calculator lexer_test
printf 'if hello\n' | ./if_else/lexer_test
printf '12+3\n' | ./sample_calculator/lexer_test
```

程序输出 Token 编号以及相应的单词或整数，可用于观察词法分析结果。

## 错误处理与测试

两个语法分析器均按行读取输入，支持空行、CRLF 换行和末尾没有换行符的输入。终端交互时可用 Ctrl+D 结束输入。

非法字符不会被忽略。发生词法或语法错误时，程序向标准错误输出诊断信息，并尝试从下一行继续分析；只要本次运行中出现过错误，最终退出状态即为非零。

运行回归测试：

```bash
sh test.sh
```

测试覆盖运算符优先级、括号、嵌套 if/else、非法输入、整数溢出、错误恢复和独立词法分析。其中算术溢出测试使用常见的 32 位 C `int`。

## 清理

```bash
make -C if_else clean
make -C sample_calculator clean
```

## License

[MIT + NO CLAUDE License (MITNC-1.0)](LICENSE)
