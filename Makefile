# 编译器设置
CC := gcc
MKDIR = mkdir
RM = rm
CFLAGS := -Wall -Wextra -I./static_lib -I./static_lib2 -I./shared_lib
LDFLAGS := -L. -L./build -Wl

# 目标文件
TARGET := build/main_program
STATIC_LIB := build/libstatic.a
STATIC_LIB2 := build/libstatic2.a
SHARED_LIB := build/libshared.so

# 源文件
APP_SRCS := app/main.c
STATIC_SRCS := static_lib/static.c
STATIC_SRCS2 := static_lib2/static2.c
SHARED_SRCS := shared_lib/shared.c

# 生成的目标文件
APP_OBJS := $(APP_SRCS:.c=.o)
STATIC_OBJS := $(STATIC_SRCS:.c=.o)
STATIC_OBJS2 := $(STATIC_SRCS2:.c=.o)
SHARED_OBJS := $(SHARED_SRCS:.c=.o)

.PHONY: all clean

all: $(TARGET)

# 主程序依赖静态库和动态库
# $(TARGET): $(APP_OBJS) $(STATIC_LIB) $(SHARED_LIB)
$(TARGET): $(APP_OBJS) $(SHARED_LIB)
	$(CC) $(CFLAGS) $< -o $@ $(LDFLAGS) -lstatic -lshared

# 静态库规则
$(STATIC_LIB2): $(STATIC_OBJS2)
	ar rcs $@ $^

$(STATIC_LIB): $(STATIC_OBJS) $(STATIC_OBJS2)
	ar rcs $@ $^

# 动态库规则
$(SHARED_LIB): $(SHARED_OBJS) $(STATIC_LIB)
	$(CC) -shared -fPIC $^ -o $@

# 通用编译规则
%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

# 清理
clean:
	$(RM) -rf build/*
	$(RM) -f $(TARGET) $(STATIC_LIB2) $(STATIC_LIB)  $(SHARED_LIB) $(STATIC_OBJS2) $(STATIC_OBJS)  $(SHARED_OBJS) $(APP_OBJS)
