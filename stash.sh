#!/bin/sh

# 检查是否提供了路径参数
if [ $# -eq 0 ]; then
    echo "错误：请至少提供一个路径参数"
    echo "用法: sh stash.sh <path1> [path2] ... [pathn]"
    exit 1
fi

# 构建基础文件名
BASE_NAME="stash"
EXTENSION=".patch"
BASE_FILE="${BASE_NAME}${EXTENSION}"

# 检查文件是否存在，如果存在则添加数字后缀
if [ -f "$BASE_FILE" ]; then
    counter=1
    while [ -f "${BASE_NAME}_${counter}${EXTENSION}" ]; do
        counter=$((counter + 1))
    done
    OUTPUT_FILE="${BASE_NAME}_${counter}${EXTENSION}"
    echo "文件 $BASE_FILE 已存在，使用 $OUTPUT_FILE"
else
    OUTPUT_FILE="$BASE_FILE"
fi

# 执行git diff命令
echo "正在生成补丁文件: $OUTPUT_FILE"
git diff -p "$@" > "$OUTPUT_FILE"

# 检查命令执行结果
if [ $? -eq 0 ]; then
    echo "补丁文件已成功生成: $OUTPUT_FILE"
    # 显示文件大小
    file_size=$(du -h "$OUTPUT_FILE" | cut -f1)
    echo "文件大小: $file_size"
else
    echo "错误：git diff 命令执行失败"
    # 如果生成失败，删除可能创建的空文件
    if [ -f "$OUTPUT_FILE" ] && [ ! -s "$OUTPUT_FILE" ]; then
        rm -f "$OUTPUT_FILE"
    fi
    exit 1
fi

# 如果补丁文件为空，给出提示
if [ ! -s "$OUTPUT_FILE" ]; then
    echo "警告：生成的补丁文件为空（没有变更内容）"
fi
