CMINUS 编译器 —— 实验一：词法分析与语法分析
=================================================

1. 简介

本程序对 CMINUS 语言源代码进行词法分析和语法分析：
- 无错误时：输出语法树的先序遍历结果
- 有错误时：输出所有词法/语法错误信息
  格式: Error type [A/B] at Line [行号]: [说明文字]


2. 编译

需要 GNU Flex, GNU Bison, GCC。在项目目录下执行：

    make clean
    make parser

生成可执行文件 parser。


3. 运行

    ./parser <输入文件名>

示例：

    ./parser tests/test03_inc_func.cminus


4. CMINUS 语言支持

4.1 类型
    int, float, struct（结构体）

4.2 语句
    表达式语句、复合语句（{}）、if / if-else、while、return

4.3 表达式
    支持全部运算符，8 级优先级：
    优先级  运算符                    结合性
    ──────────────────────────────────────
    1(最高) () [] .                  左结合
    2        -（取负） !              右结合
    3        *  /                    左结合
    4        +  -                    左结合
    5        < <= > >= == !=         左结合
    6        &&                      左结合
    7        ||                      左结合
    8(最低) =                        右结合

4.4 其他特性
    - 多维数组：int a[10][20];
    - 函数定义与调用（支持参数列表）
    - 局部变量定义与初始化：int a = 5;
    - 结构体成员访问：p.x

4.5 选做功能
    - 八进制整数（0 前缀，如 0123）和十六进制整数（0x 前缀，如 0x1F）
    - 指数形式浮点数（如 1.05e-4、.5E03）
    - 单行注释 // 和多行注释 /* */，含嵌套/未闭合错误检测


5. 错误类型

    Error type A : 词法错误
        - 未定义字符（如 ~ @ #）
        - 格式错误的整数/浮点数（如 09、0x1G、1.05e）
        - 嵌套或未闭合的多行注释

    Error type B : 语法错误
        - 违反文法的语句结构（如缺少分号、括号不匹配）
        - 表达式语法错误


6. 树输出格式

    - 非终结符（语法单元）：名称 (行号)
    - 终结符（词法单元）：名称
    - 特殊终结符带值：
      ID: 标识符名
      TYPE: int 或 float
      INT: 十进制数值
      FLOAT: 浮点数值
    - 每层子节点缩进 2 个空格
    - 产生 ε 的语法单元不输出


7. 使用示例

输入文件 test.cminus：
    int inc()
    {
        int i;
        i = i + 1;
    }

运行：
    ./parser test.cminus

输出：
    Program (1)
      ExtDefList (1)
        ExtDef (1)
          Specifier (1)
            TYPE: int
          FunDec (1)
            ID: inc
            LP
            RP
          CompSt (2)
            LC
            DefList (3)
              Def (3)
                Specifier (3)
                  TYPE: int
                DecList (3)
                  Dec (3)
                    VarDec (3)
                      ID: i
                SEMI
            StmtList (4)
              Stmt (4)
                Exp (4)
                  Exp (4)
                    ID: i
                  ASSIGNOP
                  Exp (4)
                    Exp (4)
                      ID: i
                    PLUS
                    Exp (4)
                      INT: 1
                SEMI
            RC


8. 测试文件

tests/ 目录下包含 21 个测试用例，覆盖基本功能及选做功能：

    test01_empty.cminus           空文件
    test02_simple_var.cminus      简单变量声明
    test03_inc_func.cminus        函数定义与表达式
    test04_lex_error.cminus       词法错误（非法字符）
    test05_syntax_error.cminus    语法错误（缺分号/错误访问）
    test06_all_ops.cminus         全部运算符优先级
    test07_arrays.cminus          多维数组
    test08_struct.cminus          结构体定义与引用
    test09_dangling_else.cminus   悬垂 else
    test10_while.cminus           while 循环
    test11_func_call.cminus       函数调用
    test12_struct_access.cminus   结构体成员访问
    test13_octal_hex.cminus       八进制整数
    test13b_hex.cminus            十六进制整数
    test14_bad_octal.cminus       错误八进制
    test15_bad_hex.cminus         错误十六进制
    test16_exp_float.cminus       指数浮点数
    test17_bad_exp.cminus         错误指数浮点数
    test18_comments.cminus        注释处理
    test19_nested_comment.cminus  嵌套注释错误
    test20_float_ops.cminus       浮点表达式
    test21_zero.cminus            零值处理


9. 文件结构

    src/
      ast.h / ast.c    语法树数据结构与操作函数
      lex.l            词法分析器（Flex）
      syntax.y         语法分析器（Bison）
    Makefile           构建脚本
    tests/             测试用例目录
    课程设计说明/       课程设计文档及参考资料
    README.txt         本文档
