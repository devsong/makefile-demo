#!/bin/bash

# 构建项目
echo "Building project..."
make || exit 1

# 运行程序
echo -e "\nRunning program:"
./build/main_program

# 检查文件类型
echo -e "\nFile types:"
file build/main_program
file build/libstatic.a
file build/libshared.so

# 清理
echo -e "\nCleaning up..."
make clean
