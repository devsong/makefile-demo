# Makefile 演示项目

这是一个演示如何使用 Makefile 构建包含静态库和动态库的 C 语言项目的示例。

## 项目概述

本项目展示了以下内容：
- 如何编写 Makefile 来管理多模块 C 项目
- 如何创建和链接静态库（`.a` 文件）
- 如何创建和链接动态库（`.so` 文件）
- 静态库之间的依赖关系
- 动态库依赖静态库的场景

## 项目结构

```
project/
├── app/                    # 主应用程序
│   ├── main.c             # 程序入口
│   └── build/             # 应用程序构建输出
│       ├── main_program   # 可执行文件
│       └── main.o         # 对象文件
├── static_lib/            # 静态库1
│   ├── static.c
│   ├── static.h
│   └── build/             # 静态库1构建输出
│       ├── libstatic.a    # 静态库文件
│       └── static.o       # 对象文件
├── static_lib2/           # 静态库2
│   ├── static2.c
│   ├── static2.h
│   └── build/             # 静态库2构建输出
│       ├── libstatic2.a   # 静态库文件
│       └── static2.o      # 对象文件
├── shared_lib/            # 动态库
│   ├── shared.c
│   ├── shared.h
│   └── build/             # 动态库构建输出
│       ├── libshared.so/.dylib  # 动态库文件
│       └── shared.o       # 对象文件
├── Makefile              # 构建配置文件
└── test.sh               # 测试脚本
```

## 模块说明

### 1. static_lib2（静态库2）
- **文件**: `static_lib2/static2.c`, `static_lib2/static2.h`
- **功能**: 提供基础的加法函数 `s_add_2(int a, int b)`
- **依赖**: 无
- **输出**: `static_lib2/build/libstatic2.a`

### 2. static_lib（静态库1）
- **文件**: `static_lib/static.c`, `static_lib/static.h`
- **功能**: 
  - 提供 `static_function()` 函数
  - 提供 `s_add(int a, int b)` 函数，内部调用 `static_lib2` 的 `s_add_2()`
- **依赖**: `static_lib2`
- **输出**: `static_lib/build/libstatic.a`（包含 `static_lib2` 的对象文件）

### 3. shared_lib（动态库）
- **文件**: `shared_lib/shared.c`, `shared_lib/shared.h`
- **功能**: 
  - 提供 `shared_function()` 函数
  - 内部定义了自己的 `s_add()` 函数（与静态库中的同名函数不同）
- **依赖**: `static_lib`
- **输出**: `shared_lib/build/libshared.so`（Linux）或 `shared_lib/build/libshared.dylib`（macOS）

### 4. app（主程序）
- **文件**: `app/main.c`
- **功能**: 
  - 调用动态库的 `shared_function()`
  - 调用静态库的 `s_add()` 函数
- **依赖**: `shared_lib`, `static_lib`
- **输出**: `app/build/main_program`

## 构建流程

项目的构建顺序如下：

```
1. 编译 static_lib2 的对象文件
   └─> 创建 libstatic2.a

2. 编译 static_lib 的对象文件
   └─> 将 static_lib 和 static_lib2 的对象文件打包成 libstatic.a

3. 编译 shared_lib 的对象文件
   └─> 链接 libstatic.a，创建 libshared.so

4. 编译 app/main.c
   └─> 链接 libstatic.a 和 libshared.so，生成最终可执行文件
```

## 使用方法

### 快速开始

#### 1. 查看帮助信息

```bash
make help
```

#### 2. 编译项目（发布模式）

```bash
make
```

或者

```bash
make all
```

这将会：
1. 显示构建配置信息
2. 在各模块下创建 `build` 目录
3. 编译所有源文件，对象文件放在各自模块的 `build` 目录
4. 创建静态库 `static_lib2/build/libstatic2.a` 和 `static_lib/build/libstatic.a`
5. 创建动态库 `shared_lib/build/libshared.so`（Linux）或 `shared_lib/build/libshared.dylib`（macOS）
6. 链接主程序 `app/build/main_program`

#### 3. 编译项目（调试模式）

```bash
make DEBUG=1
```

调试模式会：
- 添加调试符号（`-g`）
- 禁用优化（`-O0`）
- 定义 `DEBUG` 宏

#### 4. 构建并运行

```bash
make run
```

这个命令会自动构建项目并运行程序，同时正确设置动态库路径。

预期输出：
```
Running main program
the result is -1 
This is a function from shared library
s_add result 3
```

#### 5. 查看构建信息

```bash
make info
```

显示当前的编译器、系统、构建类型等配置信息。

#### 6. 清理构建文件

```bash
make clean        # 清理生成的文件
make distclean    # 完全清理（包括 build 目录）
```

#### 7. 重新构建

```bash
make rebuild      # 等同于 make clean && make
```

### 使用测试脚本

项目还提供了一个传统的测试脚本：

```bash
./test.sh
```

该脚本会自动执行以下操作：
1. 构建项目
2. 运行程序
3. 显示生成文件的类型信息
4. 清理构建文件

## Makefile 详解

### 主要特性

优化后的 Makefile 包含以下特性：

1. **跨平台支持** - 自动检测操作系统（macOS/Linux），适配动态库扩展名
2. **调试/发布模式** - 支持通过 `DEBUG=1` 切换构建模式
3. **自动依赖管理** - 自动生成和包含头文件依赖关系
4. **详细的构建输出** - 清晰显示每个编译步骤
5. **丰富的目标** - 提供 help、info、run、rebuild 等实用目标
6. **正确的 PIC 处理** - 动态库源文件使用 `-fPIC` 编译

### 编译器设置

- `CC := gcc` - 使用 GCC 编译器
- `AR := ar` - 静态库打包工具
- `CFLAGS` - 编译选项，包含：
  - `-Wall -Wextra` - 启用所有警告
  - `-std=c11` - 使用 C11 标准
  - `-I` 选项 - 指定头文件搜索路径
  - 发布模式：`-O2 -DNDEBUG`
  - 调试模式：`-g -O0 -DDEBUG`

### 关键规则

1. **静态库创建**
   ```makefile
   $(STATIC_LIB): $(STATIC_OBJS) $(STATIC_LIB2)
       ar rcs $@ $(STATIC_OBJS) $(STATIC_OBJS2)
   ```
   使用 `ar` 命令将多个对象文件打包成静态库

2. **动态库创建**
   ```makefile
   $(SHARED_LIB): $(SHARED_OBJS) $(STATIC_LIB)
       $(CC) $(SHARED_LIB_FLAGS) $(PIC_FLAGS) $^ -o $@
   ```
   使用 `-shared`（Linux）或 `-dynamiclib`（macOS）和 `-fPIC` 创建动态库

3. **可执行文件链接**
   ```makefile
   $(TARGET): $(APP_OBJS) $(SHARED_LIB) $(STATIC_LIB)
       $(CC) $(CFLAGS) $(APP_OBJS) -o $@ $(LDFLAGS) $(LDLIBS)
   ```
   链接应用程序对象文件和所需的库

### 可用的 Make 目标

| 目标 | 说明 |
|------|------|
| `make` 或 `make all` | 构建整个项目（默认发布模式） |
| `make clean` | 清理所有生成的文件 |
| `make distclean` | 完全清理（包括 build 目录） |
| `make rebuild` | 清理后重新构建 |
| `make run` | 构建并运行程序 |
| `make info` | 显示构建配置信息 |
| `make help` | 显示帮助信息 |
| `make DEBUG=1` | 以调试模式构建 |

## 技术要点

### 1. 符号冲突处理
项目中存在一个有趣的场景：`static_lib` 和 `shared_lib` 都定义了 `s_add()` 函数，但实现不同：
- `static_lib` 中的 `s_add()` 调用 `s_add_2()` 实现加法
- `shared_lib` 中的 `s_add()` 实现减法

由于链接顺序和符号解析规则，程序运行时会根据链接方式选择不同的实现。

### 2. 库的依赖关系
- `libstatic.a` 包含了 `libstatic2.a` 的对象文件
- `libshared.so` 链接了 `libstatic.a`
- 主程序同时链接静态库和动态库

### 3. 位置无关代码（PIC）
动态库使用 `-fPIC` 选项编译，确保代码可以在内存的任意位置加载。

## 系统要求

- GCC 编译器
- GNU Make
- Linux/Unix 系统（或支持 `.so` 动态库的系统）
- Bash shell（用于运行 test.sh）

## 优化亮点

### 1. 跨平台兼容性

Makefile 自动检测操作系统并适配：

```makefile
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    SHARED_LIB_EXT := dylib
    SHARED_LIB_FLAGS := -dynamiclib
else
    SHARED_LIB_EXT := so
    SHARED_LIB_FLAGS := -shared
endif
```

### 2. 调试/发布模式切换

通过 `DEBUG=1` 参数轻松切换：

```bash
make              # 发布模式：-O2 优化
make DEBUG=1      # 调试模式：-g -O0，包含调试符号
```

### 3. 自动依赖管理

Makefile 会自动生成和维护头文件依赖关系，修改头文件后会自动重新编译相关源文件。

### 4. 清晰的构建输出

每个编译步骤都有清晰的提示：
```
→ 编译: app/main.c
→ 编译 (PIC): shared_lib/shared.c
→ 创建静态库: build/libstatic.a
→ 创建动态库: build/libshared.dylib
→ 链接主程序: build/main_program
✓ 构建完成 [release]
```

### 5. 正确的 PIC 处理

动态库的源文件使用 `-fPIC` 编译，确保位置无关代码：

```makefile
shared_lib/%.o: shared_lib/%.c
    $(CC) $(CFLAGS) $(PIC_FLAGS) -c $< -o $@
```

### 6. 智能的运行目标

`make run` 会自动设置正确的库路径环境变量：
- Linux: `LD_LIBRARY_PATH`
- macOS: `DYLD_LIBRARY_PATH`

### 7. 模块化的构建目录

每个模块的构建产物都放在各自模块的 `build` 目录下，便于管理和清理：
- `app/build/` - 主程序及其对象文件
- `static_lib/build/` - 静态库1及其对象文件
- `static_lib2/build/` - 静态库2及其对象文件
- `shared_lib/build/` - 动态库及其对象文件

## 注意事项

1. ✅ 各模块的 `build/` 目录会自动创建，无需手动创建
2. ✅ 使用 `make run` 运行程序，无需手动设置环境变量
3. ✅ Makefile 已自动处理 macOS 和 Linux 的差异
4. ✅ 构建产物按模块组织，便于管理和清理
5. 如果手动运行程序，需要设置库路径：
   ```bash
   # Linux
   LD_LIBRARY_PATH=./shared_lib/build ./app/build/main_program
   
   # macOS
   DYLD_LIBRARY_PATH=./shared_lib/build ./app/build/main_program
   ```

## 学习价值

这个项目适合用于学习：
- Makefile 的编写和使用
- C 语言项目的模块化组织
- 静态库和动态库的创建与使用
- 库之间的依赖关系管理
- 符号解析和链接过程
- 跨平台构建系统设计
- 调试和发布版本管理

## 相关文档

- 📖 **[README.md](README.md)** - 项目主文档（本文件）
- 🚀 **[QUICK_REFERENCE.md](QUICK_REFERENCE.md)** - 快速参考卡片
- 📝 **[MAKEFILE_IMPROVEMENTS.md](MAKEFILE_IMPROVEMENTS.md)** - Makefile 优化详解

### 文档说明

| 文档 | 适合人群 | 内容 |
|------|----------|------|
| README.md | 所有用户 | 项目概述、使用方法、技术要点 |
| QUICK_REFERENCE.md | 日常使用 | 常用命令、快速查询、故障排除 |
| MAKEFILE_IMPROVEMENTS.md | 深入学习 | 优化前后对比、技术细节、最佳实践 |

## 许可证

本项目仅用于教学和演示目的。

