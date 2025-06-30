#!/bin/bash

# 构建项目
echo "Building project..."
make || exit 1

# 运行程序
echo -e "\nRunning program:"
./app/main_program

# 检查文件类型
echo -e "\nFile types:"
file app/main_program
file libstatic.a
file libshared.so

# 清理
echo -e "\nCleaning up..."
make clean
