#!/bin/bash

HEADING_DATE="$(TZ='Asia/Shanghai' date +'%Y-%m-%d %H:%M:%S CST')"
echo -ne "\e[0;36m"
cat <<-EOF
########################################################################
                   https://github.com/ningyvu/NodeQuality
        报告时间：$HEADING_DATE  脚本版本：v0.0.1
        报告服务：https://nodequality.org
########################################################################
EOF
echo -ne "\033[0m"
