# Makefile 快速参考

## 常用命令

### 基本操作

```bash
make              # 构建项目（发布模式）
make clean        # 清理构建文件
make run          # 构建并运行
make help         # 显示帮助信息
```

### 调试开发

```bash
make DEBUG=1      # 调试模式构建
make run DEBUG=1  # 调试模式运行
make rebuild      # 完全重新构建
```

### 信息查看

```bash
make info         # 查看构建配置
make help         # 查看所有命令
make -n           # 预览构建命令（不执行）
```

### 清理操作

```bash
make clean        # 清理生成的文件
make distclean    # 完全清理（包括 build 目录）
```

## 构建模式对比

| 特性 | 发布模式 | 调试模式 |
|------|----------|----------|
| 命令 | `make` | `make DEBUG=1` |
| 优化级别 | `-O2` | `-O0` |
| 调试符号 | ❌ 无 | ✅ `-g` |
| 宏定义 | `NDEBUG` | `DEBUG` |
| 二进制大小 | 小 | 大 |
| 运行速度 | 快 | 慢 |
| 可调试性 | ❌ | ✅ |
| 用途 | 生产环境 | 开发调试 |

## 目录结构

```
project/
├── app/                    # 应用程序源码
│   └── main.c
├── static_lib/            # 静态库1
│   ├── static.c
│   └── static.h
├── static_lib2/           # 静态库2
│   ├── static2.c
│   └── static2.h
├── shared_lib/            # 动态库
│   ├── shared.c
│   └── shared.h
├── build/                 # 构建输出（自动创建）
│   ├── main_program       # 可执行文件
│   ├── libstatic.a        # 静态库
│   ├── libstatic2.a       # 静态库2
│   └── libshared.so/.dylib # 动态库
├── Makefile              # 构建脚本
├── README.md             # 项目文档
├── MAKEFILE_IMPROVEMENTS.md  # 优化说明
└── QUICK_REFERENCE.md    # 本文件
```

## 构建流程

```
1. 编译 static_lib2/*.c → static_lib2/*.o
   ↓
2. 打包 → build/libstatic2.a
   ↓
3. 编译 static_lib/*.c → static_lib/*.o
   ↓
4. 打包（包含 libstatic2.a）→ build/libstatic.a
   ↓
5. 编译 shared_lib/*.c (PIC) → shared_lib/*.o
   ↓
6. 链接（包含 libstatic.a）→ build/libshared.so/.dylib
   ↓
7. 编译 app/*.c → app/*.o
   ↓
8. 链接 → build/main_program
```

## 环境变量

### Linux

```bash
# 运行时库路径
export LD_LIBRARY_PATH=./build:$LD_LIBRARY_PATH
./build/main_program
```

### macOS

```bash
# 运行时库路径
export DYLD_LIBRARY_PATH=./build:$DYLD_LIBRARY_PATH
./build/main_program
```

### 使用 make run（推荐）

```bash
make run          # 自动设置环境变量
```

## 常见问题

### Q: 如何查看详细的编译命令？

```bash
make -n           # 预览命令（不执行）
```

或者移除 Makefile 中的 `@` 符号来显示所有命令。

### Q: 如何添加新的源文件？

只需将 `.c` 文件放入相应目录，Makefile 会自动发现：
- `app/*.c` - 应用程序
- `static_lib/*.c` - 静态库1
- `static_lib2/*.c` - 静态库2
- `shared_lib/*.c` - 动态库

### Q: 如何修改编译选项？

编辑 Makefile 中的 `CFLAGS` 变量：

```makefile
CFLAGS := -Wall -Wextra -std=c11
```

### Q: 动态库找不到怎么办？

使用 `make run` 自动设置路径，或手动设置：

```bash
# Linux
LD_LIBRARY_PATH=./build ./build/main_program

# macOS
DYLD_LIBRARY_PATH=./build ./build/main_program
```

### Q: 如何切换编译器？

```bash
make CC=clang     # 使用 clang
make CC=gcc-11    # 使用 gcc-11
```

### Q: 修改头文件后需要重新编译吗？

✅ 不需要手动操作，Makefile 会自动检测头文件依赖并重新编译相关文件。

## 性能提示

### 并行编译

```bash
make -j4          # 使用 4 个并行任务
make -j$(nproc)   # 使用所有 CPU 核心（Linux）
make -j$(sysctl -n hw.ncpu)  # 使用所有 CPU 核心（macOS）
```

### 增量编译

Makefile 支持增量编译，只重新编译修改过的文件：

```bash
# 首次构建
make              # 编译所有文件

# 修改一个文件后
make              # 只重新编译修改的文件及其依赖
```

## 调试技巧

### 使用 GDB 调试

```bash
# 构建调试版本
make DEBUG=1

# 使用 GDB
gdb ./build/main_program

# GDB 命令
(gdb) break main
(gdb) run
(gdb) step
(gdb) print variable_name
```

### 使用 LLDB 调试（macOS）

```bash
# 构建调试版本
make DEBUG=1

# 使用 LLDB
lldb ./build/main_program

# LLDB 命令
(lldb) breakpoint set --name main
(lldb) run
(lldb) step
(lldb) print variable_name
```

### 查看库依赖

```bash
# Linux
ldd build/main_program

# macOS
otool -L build/main_program
```

### 查看符号表

```bash
# 查看静态库符号
nm build/libstatic.a

# 查看动态库符号
nm build/libshared.so    # Linux
nm build/libshared.dylib # macOS

# 查看可执行文件符号
nm build/main_program
```

## 最佳实践

### 开发流程

1. **开始开发**
   ```bash
   make DEBUG=1      # 构建调试版本
   ```

2. **快速测试**
   ```bash
   make run DEBUG=1  # 运行调试版本
   ```

3. **修改代码后**
   ```bash
   make DEBUG=1      # 增量编译
   ```

4. **准备发布**
   ```bash
   make rebuild      # 清理后构建发布版本
   ```

### 代码修改后的构建策略

| 修改内容 | 推荐命令 | 原因 |
|----------|----------|------|
| 修改 `.c` 文件 | `make` | 增量编译即可 |
| 修改 `.h` 文件 | `make` | 自动检测依赖 |
| 修改 Makefile | `make rebuild` | 确保规则正确应用 |
| 切换构建模式 | `make rebuild DEBUG=1` | 避免混用不同模式的文件 |
| 遇到奇怪问题 | `make distclean && make` | 完全清理后重建 |

## 扩展阅读

- [GNU Make 官方文档](https://www.gnu.org/software/make/manual/)
- [GCC 编译选项](https://gcc.gnu.org/onlinedocs/gcc/Option-Summary.html)
- [静态库和动态库](https://tldp.org/HOWTO/Program-Library-HOWTO/)

## 快速故障排除

| 问题 | 可能原因 | 解决方案 |
|------|----------|----------|
| `make: *** No targets specified` | 没有默认目标 | 运行 `make all` |
| `cannot find -lshared` | 动态库未构建 | 运行 `make clean && make` |
| `*.dylib: image not found` | 运行时找不到库 | 使用 `make run` |
| 修改头文件后未重新编译 | 依赖文件损坏 | 运行 `make rebuild` |
| 编译警告 | 代码问题 | 修复代码或调整 `CFLAGS` |

## 联系方式

如有问题或建议，请查看项目文档：
- `README.md` - 项目说明
- `MAKEFILE_IMPROVEMENTS.md` - 优化详解

