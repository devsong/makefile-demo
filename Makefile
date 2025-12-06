# ============================================================================
# Makefile 配置
# ============================================================================

# 编译器设置
CC := gcc
AR := ar
MKDIR := mkdir -p
RM := rm -f
RMDIR := rm -rf

# 检测操作系统
UNAME_S := $(shell uname -s)
ifeq ($(UNAME_S),Darwin)
    SHARED_LIB_EXT := dylib
    SHARED_LIB_FLAGS := -dynamiclib
else
    SHARED_LIB_EXT := so
    SHARED_LIB_FLAGS := -shared
endif

# 编译标志
CFLAGS := -Wall -Wextra -std=c11
CFLAGS += -I./static_lib -I./static_lib2 -I./shared_lib

# 动态库编译需要位置无关代码
PIC_FLAGS := -fPIC

# 调试/发布模式 (使用 make DEBUG=1 启用调试模式)
ifdef DEBUG
    CFLAGS += -g -O0 -DDEBUG
    BUILD_TYPE := debug
else
    CFLAGS += -O2 -DNDEBUG
    BUILD_TYPE := release
endif

# ============================================================================
# 目录和文件定义
# ============================================================================

# 各模块的构建目录
APP_BUILD_DIR := app/build
STATIC_BUILD_DIR := static_lib/build
STATIC2_BUILD_DIR := static_lib2/build
SHARED_BUILD_DIR := shared_lib/build

# 目标文件（放在各自模块的 build 目录下）
TARGET := $(APP_BUILD_DIR)/main_program
STATIC_LIB := $(STATIC_BUILD_DIR)/libstatic.a
STATIC_LIB2 := $(STATIC2_BUILD_DIR)/libstatic2.a
SHARED_LIB := $(SHARED_BUILD_DIR)/libshared.$(SHARED_LIB_EXT)

# 源文件
APP_SRCS := $(wildcard app/*.c)
STATIC_SRCS := $(wildcard static_lib/*.c)
STATIC_SRCS2 := $(wildcard static_lib2/*.c)
SHARED_SRCS := $(wildcard shared_lib/*.c)

# 目标文件（放在各自模块的 build 目录下）
APP_OBJS := $(APP_SRCS:app/%.c=$(APP_BUILD_DIR)/%.o)
STATIC_OBJS := $(STATIC_SRCS:static_lib/%.c=$(STATIC_BUILD_DIR)/%.o)
STATIC_OBJS2 := $(STATIC_SRCS2:static_lib2/%.c=$(STATIC2_BUILD_DIR)/%.o)
SHARED_OBJS := $(SHARED_SRCS:shared_lib/%.c=$(SHARED_BUILD_DIR)/%.o)

# 所有目标文件（用于清理）
ALL_OBJS := $(APP_OBJS) $(STATIC_OBJS) $(STATIC_OBJS2) $(SHARED_OBJS)

# 所有库文件
ALL_LIBS := $(STATIC_LIB) $(STATIC_LIB2) $(SHARED_LIB)

# 所有构建目录
ALL_BUILD_DIRS := $(APP_BUILD_DIR) $(STATIC_BUILD_DIR) $(STATIC2_BUILD_DIR) $(SHARED_BUILD_DIR)

# 链接标志（需要包含所有库的构建目录，必须在目录定义之后）
LDFLAGS := -L$(STATIC_BUILD_DIR) -L$(SHARED_BUILD_DIR)
LDLIBS := -lstatic -lshared

# ============================================================================
# 伪目标声明
# ============================================================================

.PHONY: all clean rebuild help run info dirs

# 默认目标
.DEFAULT_GOAL := all

# ============================================================================
# 主要构建规则
# ============================================================================

all: info dirs $(TARGET)
	@echo "✓ 构建完成 [$(BUILD_TYPE)]"
	@echo "  可执行文件: $(TARGET)"

# 创建必要的目录
dirs:
	@$(MKDIR) $(ALL_BUILD_DIRS)

# 主程序链接规则
$(TARGET): $(APP_OBJS) $(SHARED_LIB) $(STATIC_LIB) | $(APP_BUILD_DIR)
	@echo "→ 链接主程序: $@"
	$(CC) $(CFLAGS) $(APP_OBJS) -o $@ $(LDFLAGS) $(LDLIBS)

# ============================================================================
# 静态库构建规则
# ============================================================================

# 静态库2 (基础库)
$(STATIC_LIB2): $(STATIC_OBJS2) | $(STATIC2_BUILD_DIR)
	@echo "→ 创建静态库: $@"
	$(AR) rcs $@ $^

# 静态库1 (包含静态库2的对象文件)
$(STATIC_LIB): $(STATIC_OBJS) $(STATIC_LIB2) | $(STATIC_BUILD_DIR)
	@echo "→ 创建静态库: $@"
	$(AR) rcs $@ $(STATIC_OBJS) $(STATIC_OBJS2)

# ============================================================================
# 动态库构建规则
# ============================================================================

# 动态库 (链接静态库)
$(SHARED_LIB): $(SHARED_OBJS) $(STATIC_LIB) | $(SHARED_BUILD_DIR)
	@echo "→ 创建动态库: $@"
	$(CC) $(SHARED_LIB_FLAGS) $(PIC_FLAGS) $^ -o $@

# ============================================================================
# 编译规则
# ============================================================================

# 应用程序对象文件（放在 app/build 目录）
$(APP_BUILD_DIR)/%.o: app/%.c | $(APP_BUILD_DIR)
	@echo "→ 编译: $<"
	$(CC) $(CFLAGS) -c $< -o $@

# 静态库对象文件（放在 static_lib/build 目录）
$(STATIC_BUILD_DIR)/%.o: static_lib/%.c | $(STATIC_BUILD_DIR)
	@echo "→ 编译: $<"
	$(CC) $(CFLAGS) -c $< -o $@

# 静态库2对象文件（放在 static_lib2/build 目录）
$(STATIC2_BUILD_DIR)/%.o: static_lib2/%.c | $(STATIC2_BUILD_DIR)
	@echo "→ 编译: $<"
	$(CC) $(CFLAGS) -c $< -o $@

# 动态库对象文件（放在 shared_lib/build 目录，需要 PIC）
$(SHARED_BUILD_DIR)/%.o: shared_lib/%.c | $(SHARED_BUILD_DIR)
	@echo "→ 编译 (PIC): $<"
	$(CC) $(CFLAGS) $(PIC_FLAGS) -c $< -o $@

# ============================================================================
# 依赖关系生成
# ============================================================================

# 自动生成依赖关系
-include $(ALL_OBJS:.o=.d)

# 应用程序依赖文件
$(APP_BUILD_DIR)/%.d: app/%.c | $(APP_BUILD_DIR)
	@set -e; $(RM) $@; \
	$(CC) -MM $(CFLAGS) $< | sed 's,\($*\)\.o[ :]*,$(APP_BUILD_DIR)/\1.o $@ : ,g' > $@; \
	[ -s $@ ] || $(RM) $@

# 静态库依赖文件
$(STATIC_BUILD_DIR)/%.d: static_lib/%.c | $(STATIC_BUILD_DIR)
	@set -e; $(RM) $@; \
	$(CC) -MM $(CFLAGS) $< | sed 's,\($*\)\.o[ :]*,$(STATIC_BUILD_DIR)/\1.o $@ : ,g' > $@; \
	[ -s $@ ] || $(RM) $@

# 静态库2依赖文件
$(STATIC2_BUILD_DIR)/%.d: static_lib2/%.c | $(STATIC2_BUILD_DIR)
	@set -e; $(RM) $@; \
	$(CC) -MM $(CFLAGS) $< | sed 's,\($*\)\.o[ :]*,$(STATIC2_BUILD_DIR)/\1.o $@ : ,g' > $@; \
	[ -s $@ ] || $(RM) $@

# 动态库依赖文件
$(SHARED_BUILD_DIR)/%.d: shared_lib/%.c | $(SHARED_BUILD_DIR)
	@set -e; $(RM) $@; \
	$(CC) -MM $(CFLAGS) $< | sed 's,\($*\)\.o[ :]*,$(SHARED_BUILD_DIR)/\1.o $@ : ,g' > $@; \
	[ -s $@ ] || $(RM) $@

# ============================================================================
# 清理规则
# ============================================================================

clean:
	@echo "→ 清理构建文件..."
	$(RM) $(ALL_OBJS)
	$(RM) $(ALL_OBJS:.o=.d)
	$(RM) $(ALL_LIBS)
	$(RM) $(TARGET)
	@for dir in $(ALL_BUILD_DIRS); do \
		if [ -d $$dir ] && [ -z "$$(ls -A $$dir)" ]; then \
			$(RMDIR) $$dir; \
		fi; \
	done
	@echo "✓ 清理完成"

# 完全清理（包括所有 build 目录）
distclean: clean
	@echo "→ 完全清理..."
	$(RMDIR) $(ALL_BUILD_DIRS)
	@echo "✓ 完全清理完成"

# ============================================================================
# 辅助目标
# ============================================================================

# 重新构建
rebuild: clean all

# 运行程序
run: all
	@echo "→ 运行程序:"
	@echo "─────────────────────────────────────"
ifeq ($(UNAME_S),Darwin)
	DYLD_LIBRARY_PATH=$(SHARED_BUILD_DIR):$$DYLD_LIBRARY_PATH ./$(TARGET)
else
	LD_LIBRARY_PATH=$(SHARED_BUILD_DIR):$$LD_LIBRARY_PATH ./$(TARGET)
endif
	@echo "─────────────────────────────────────"

# 显示构建信息
info:
	@echo "════════════════════════════════════════"
	@echo "  构建配置信息"
	@echo "════════════════════════════════════════"
	@echo "  编译器:     $(CC)"
	@echo "  系统:       $(UNAME_S)"
	@echo "  构建类型:   $(BUILD_TYPE)"
	@echo "  编译标志:   $(CFLAGS)"
	@echo "  链接标志:   $(LDFLAGS) $(LDLIBS)"
	@echo "  动态库扩展: .$(SHARED_LIB_EXT)"
	@echo "════════════════════════════════════════"
	@echo ""

# 显示帮助信息
help:
	@echo "可用的 Make 目标:"
	@echo ""
	@echo "  make [all]      - 构建项目（默认）"
	@echo "  make clean      - 清理构建文件"
	@echo "  make distclean  - 完全清理（包括 build 目录）"
	@echo "  make rebuild    - 清理后重新构建"
	@echo "  make run        - 构建并运行程序"
	@echo "  make info       - 显示构建配置信息"
	@echo "  make help       - 显示此帮助信息"
	@echo ""
	@echo "构建选项:"
	@echo ""
	@echo "  make DEBUG=1    - 启用调试模式（-g -O0）"
	@echo ""
	@echo "示例:"
	@echo ""
	@echo "  make            # 发布版本构建"
	@echo "  make DEBUG=1    # 调试版本构建"
	@echo "  make run        # 构建并运行"
	@echo "  make rebuild    # 完全重新构建"
	@echo ""
