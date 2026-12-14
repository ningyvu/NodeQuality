#!/bin/bash
# Modified by ningyvu on 2026-12-06 to use the fork's scripts and report service.

current_time="$(date +%Y_%m_%d_%H_%M_%S)"
work_dir=".nodequality$current_time"
bench_os_url="https://github.com/LloydAsp/NodeQuality/releases/download/v0.0.2/BenchOs.tar.gz"
raw_file_prefix="https://raw.githubusercontent.com/ningyvu/NodeQuality/main"
hardwarequality_script_url="https://raw.githubusercontent.com/ningyvu/HardwareQuality/main/hardware.sh"
hardwarequality_script="/tmp/nodequality-hardwarequality.sh"
ipquality_script_url="https://raw.githubusercontent.com/ningyvu/IPQuality/main/ip.sh"
ipquality_script="/tmp/nodequality-ipquality.sh"
netquality_script_url="https://raw.githubusercontent.com/ningyvu/NetQuality/main/net.sh"
netquality_script="/tmp/nodequality-netquality.sh"

if uname -m | grep -Eq 'arm|aarch64'; then
    bench_os_url="https://github.com/LloydAsp/NodeQuality/releases/download/v0.0.2/BenchOs-arm.tar.gz"
fi

header_info_filename=header_info.log
ip_quality_filename=ip_quality.log
ip_quality_json_filename=ip_quality.json
hardware_quality_filename=hardware_quality.log
hardware_quality_json_filename=hardware_quality.json
net_quality_filename=net_quality.log
net_quality_json_filename=net_quality.json
backroute_trace_filename=backroute_trace.log
backroute_trace_json_filename=backroute_trace.json
port_filename=port.log

lang="cn"
opt_ipv=""
opt_lang=""
err_code=0

declare -A LANG
# ===== English =====
LANG[en.err01]="Error: work_dir does not contain 'nodequality'!"
LANG[en.err02]="Error: Unsupported parameters!"
LANG[en.err03]="Error: the specified work_dir does not exist or is not readable/writable!"
LANG[en.cleanup]="Cleaning, please wait a moment."
LANG[en.clean_fail]="An unexpected situation occurred: the BenchOS directory mount was not cleaned up properly. For safety, please reboot and then delete this directory."
LANG[en.ask_hq]="Run HardwareQuality test? (Enter for default 'y', 'f' for fast mode, 'v' for all test details) [y/f/v/n]: "
LANG[en.ask_iq]="Run IPQuality test? (Enter for default 'y') [y/n]: "
LANG[en.ask_nq]="Run NetQuality test? (Enter for default 'y', 'l' for low-data mode) [y/l/n]: "
LANG[en.ask_bt]="Run Backroute Trace test? (Enter for default 'y') [y/n]: "
LANG[en.cleanup_before]="Clean Up before Installation"
LANG[en.loadbench]="Load BenchOs"
LANG[en.basicinfo]="Hardware Info"
LANG[en.run_hq]="Running Hardware Quality Test..."
LANG[en.run_iq]="Running IP Quality Test..."
LANG[en.run_nq]="Running Network Quality Test..."
LANG[en.run_bt]="Running Backroute Trace..."
LANG[en.report_link]="Report Link: "
LANG[en.cleanup_after]="Clean Up after Installation"
# ===== Chinese =====
LANG[cn.err01]="错误：work_dir不包含'nodequality'！"
LANG[cn.err02]="错误：不支持的参数！"
LANG[cn.err03]="错误：指定的 work_dir 不存在，或不可读/不可写！"
LANG[cn.cleanup]="清理中，请稍后。"
LANG[cn.clean_fail]="出现了预料之外的情况，BenchOS目录的挂载未被清理干净，保险起见请重启后删除该目录。"
LANG[cn.ask_hq]="运行 HardwareQuality 测试？（回车默认 'y'，'f' 为快速模式，'v' 为深度模式）[y/f/v/n]："
LANG[cn.ask_iq]="运行 IPQuality 测试？（回车默认 'y'）[y/n]："
LANG[cn.ask_nq]="运行 NetQuality 测试？（回车默认 'y'，'l' 为低流量模式）[y/l/n]："
LANG[cn.ask_bt]="运行 回程路由追踪（Backroute Trace）测试？（回车默认 'y'）[y/n]："
LANG[cn.cleanup_before]="安装前清理"
LANG[cn.loadbench]="加载 BenchOs"
LANG[cn.basicinfo]="硬件信息"
LANG[cn.run_hq]="正在运行硬件质量测试..."
LANG[cn.run_iq]="正在运行 IP 质量测试..."
LANG[cn.run_nq]="正在运行网络质量测试..."
LANG[cn.run_bt]="正在运行回程路由追踪..."
LANG[cn.report_link]="报告链接："
LANG[cn.cleanup_after]="安装后清理"

function L(){
    local key="${lang}.${1}"
    echo "${LANG[$key]:-${LANG[en.$1]}}"
}


function start_ascii() {
    echo -e "\e[1;36m"
    cat <<'EOF'

███╗   ██╗ ██████╗ ██████╗ ███████╗ ██████╗ ██╗   ██╗ █████╗ ██╗     ██╗████████╗██╗   ██╗
████╗  ██║██╔═══██╗██╔══██╗██╔════╝██╔═══██╗██║   ██║██╔══██╗██║     ██║╚══██╔══╝╚██╗ ██╔╝
██╔██╗ ██║██║   ██║██║  ██║█████╗  ██║   ██║██║   ██║███████║██║     ██║   ██║    ╚████╔╝ 
██║╚██╗██║██║   ██║██║  ██║██╔══╝  ██║▄▄ ██║██║   ██║██╔══██║██║     ██║   ██║     ╚██╔╝  
██║ ╚████║╚██████╔╝██████╔╝███████╗╚██████╔╝╚██████╔╝██║  ██║███████╗██║   ██║      ██║   
╚═╝  ╚═══╝ ╚═════╝ ╚═════╝ ╚══════╝ ╚══▀▀═╝  ╚═════╝ ╚═╝  ╚═╝╚══════╝╚═╝   ╚═╝      ╚═╝   

EOF
    if [[ "$lang" == "en" ]]; then
        cat <<'EOF'
Benchmark script for server, collects basic hardware information, IP quality and network quality

The benchmark will be performed in a temporary system, and all traces will be deleted after that.
Therefore, it has no impact on the original environment and supports almost all linux systems.

Author: Lloyd@nodeseek.com
Fork: github.com/ningyvu/NodeQuality
Command: bash <(curl -fsSL https://raw.githubusercontent.com/ningyvu/NodeQuality/main/NodeQuality.sh)
EOF
    else
        cat <<'EOF'
网络服务器的专业测评脚本，检测硬件质量、IP质量和网络质量

脚本测试是纯净的，在临时系统中执行，之后所有的痕迹都会被删除
因此，它不会对原始环境产生任何影响，并且支持几乎所有 Linux 系统

作者：Lloyd@nodeseek.com
分叉仓库：github.com/ningyvu/NodeQuality
命令：bash <(curl -fsSL https://raw.githubusercontent.com/ningyvu/NodeQuality/main/NodeQuality.sh)
EOF
    fi
    echo -e "\033[0m"
}

function _red() {
    echo -e "\033[0;31m$1\033[0m"
}

function _yellow() {
    echo -e "\033[0;33m$1\033[0m"
}

function _blue() {
    echo -e "\033[0;36m$1\033[0m"
}

function _green() {
    echo -e "\033[0;32m$1\033[0m"
}

function _red_bold() {
    echo -e "\033[1;31m$1\033[0m"
}

function _yellow_bold() {
    echo -e "\033[1;33m$1\033[0m"
}

function _blue_bold() {
    echo -e "\033[1;36m$1\033[0m"
}

function _green_bold() {
    echo -e "\033[1;32m$1\033[0m"
}

function get_opts(){
    while getopts "D:d:46Ee" opt; do
        case $opt in
            4)
                if [[ "$opt_ipv" == "-6" ]]; then
                    opt_ipv=""
                else
                    opt_ipv="-4"
                fi
                ;;
            6)
                if [[ "$opt_ipv" == "-4" ]]; then
                    opt_ipv=""
                else
                    opt_ipv="-6"
                fi
                ;;
            D|d)
                local opt_dir="${OPTARG%/}"
                if [[ ! -d "$opt_dir" || ! -r "$opt_dir" || ! -w "$opt_dir" ]]; then
                    echo "$(L err03)"
                    exit 1
                else
                    work_dir="${opt_dir}/${work_dir}"
                fi
                ;;
            E|e)
                lang="en"
                opt_lang="-E"
                ;;
            \?) 
                echo "$(L err02)"
                ;;
        esac
    done
}

function pre_init(){
    mkdir -p "$work_dir"
    cd $work_dir
    work_dir="$(pwd)"
}

function pre_cleanup(){
    # incase interupted last time
    clear_mount
    if [[ "$work_dir" == *"nodequality"* ]]; then
        rm -rf "${work_dir}"/*
    else
        echo "$(L err01)"
        exit 1
    fi
}

function clear_mount(){
    swapoff $work_dir/swap 2>/dev/null

    umount $work_dir/BenchOs/proc/ 2> /dev/null
    umount $work_dir/BenchOs/sys/ 2> /dev/null
    umount -R $work_dir/BenchOs/dev/ 2> /dev/null
}

function load_bench_os(){
    cd $work_dir
    rm -rf BenchOs

    curl "-L#o" BenchOs.tar.gz $bench_os_url
    tar -xzf BenchOs.tar.gz     
    cd $work_dir/BenchOs

    mount -t proc /proc proc/
    mount --bind /sys sys/
    mount --rbind /dev dev/
    mount --make-rslave dev

    rm etc/resolv.conf 2>/dev/null
    cp /etc/resolv.conf etc/resolv.conf
}

function chroot_run(){
    chroot $work_dir/BenchOs /bin/bash -c "$*"
}

function load_part(){
    # gb5-test.sh, swap part
    . <(curl -sL "$raw_file_prefix/part/swap.sh")
}

function load_3rd_program(){
    local nt_arch="amd64"
    if uname -m | grep -Eq 'arm|aarch64'; then
        nt_arch="arm64"
    fi
    chroot_run wget "https://github.com/nxtrace/NTrace-core/releases/download/v1.7.7/nexttrace_linux_${nt_arch}" -qO /usr/local/bin/nexttrace
    chroot_run chmod u+x /usr/local/bin/nexttrace
}

function run_header(){
    chroot_run bash <(curl -Ls "$raw_file_prefix/part/header.sh")
}

function detect_virt() {
    local dv_sdv _pn
    if [[ -f /.dockerenv ]]; then
        echo docker
        return
    fi
    if [[ -f /run/.containerenv ]]; then
        echo podman
        return
    fi
    if [[ -f /run/systemd/container ]]; then
        cat /run/systemd/container
        return
    fi
    if command -v systemd-detect-virt >/dev/null 2>&1; then
        dv_sdv="$(systemd-detect-virt 2>/dev/null)"
        case "$dv_sdv" in
            none|"") ;;
            *) echo "$dv_sdv"; return ;;
        esac
    fi
    if [[ -r /proc/1/environ ]]; then
        case "$(tr '\0' '\n' </proc/1/environ 2>/dev/null)" in
            *container=lxc*) echo lxc; return ;;
            *container=lxd*) echo lxd; return ;;
            *container=systemd-nspawn*) echo systemd-nspawn; return ;;
        esac
    fi
    if grep -qa 'lxc' /proc/1/cgroup 2>/dev/null; then
        echo lxc
        return
    fi
    if grep -qw 'hypervisor' /proc/cpuinfo 2>/dev/null; then
        if [[ -r /sys/devices/virtual/dmi/id/product_name ]]; then
            _pn="$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null)"
            case "$_pn" in
                *VMware*) echo vmware; return ;;
                *VirtualBox*) echo oracle; return ;;
                *Parallels*) echo parallels; return ;;
                *HVM*domU*|*Xen*) echo xen; return ;;
                *Amazon*EC2*) echo amazon; return ;;
                *Google*Compute*Engine*) echo google; return ;;
                *KVM*|*Standard\ PC*|*Q35*|*i440FX*) echo kvm; return ;;
                *Microsoft*|*Virtual\ Machine*) echo microsoft; return ;;
                *BHYVE*) echo bhve; return ;;
                *Bochs*) echo bochs; return ;;
            esac
        fi
        echo kvm
        return
    fi
    echo physical-machine
}

############ 以下内容为HQ预处理部分 ############
function detect_testdev_type(){
    local dev="$1"
    dev="$(readlink -f "$dev" 2>/dev/null)"
    if [[ "$dev" == /dev/md* ]]; then
        local lvl
        lvl=$(
            awk -v md="$(basename "$dev")" '
                $1 == md {
                    for (i=1;i<=NF;i++)
                        if ($i ~ /^raid[0-9]+$/) {
                            print toupper($i)
                            exit
                        }
                }
            ' /proc/mdstat
        )
        [[ -n "$lvl" ]] && echo "$lvl" || echo "RAID"
        return
    fi
    if [[ "$dev" == /dev/mapper/* || "$dev" == /dev/dm-* ]]; then
        echo "LVM"
        return
    fi
    if lsblk -no TYPE "$dev" 2>/dev/null | grep -qE 'disk|part'; then
        echo "DISK"
        return
    fi
    echo ""
}

function get_testdev_members_from_diskinfo(){
    local dev="$1"
    local i
    for ((i=1; i<=diskinfo[raid_count]; i++)); do
        if [[ "${diskinfo[raid$i.name]}" == "$dev" ]]; then
            echo "${diskinfo[raid$i.devs]}"
            return
        fi
    done
}

function get_testdev_mount_from_diskinfo(){
    local dev="$1"
    local i
    for ((i=1; i<=diskinfo[raid_count]; i++)); do
        if [[ "${diskinfo[raid$i.name]}" == "$dev" ]]; then
            echo "${diskinfo[raid$i.mount]}"
            return
        fi
    done
}

function get_md_mount(){
    local md="$1"
    local mp=""
    mp="$(findmnt -n -o TARGET "/dev/$md" 2>/dev/null)"
    [[ -n "$mp" ]] && { echo "$mp"; return; }
    mp="$(
        lsblk -o NAME,PKNAME,TYPE,MOUNTPOINT -r 2>/dev/null \
        | awk -v md="$md" '$2==md && $4!="" {print $4}' \
        | sort -u | paste -sd "," -
    )"
    [[ -n "$mp" ]] && echo "$mp"
}

function pre_fetch_info(){
    local virt_type="$(detect_virt)"
    declare -gA osinfo
    osinfo[virt]="$virt_type"
    if [[ -r /etc/os-release ]]; then
        osinfo[os]="$(grep '^PRETTY_NAME=' /etc/os-release 2>/dev/null | head -n1 | cut -d= -f2- | tr -d '"')"
        if [[ -z "${osinfo[os]}" ]]; then
            local _os_name _os_ver
            _os_name="$(grep '^NAME=' /etc/os-release 2>/dev/null | head -n1 | cut -d= -f2- | tr -d '"')"
            _os_ver="$(grep '^VERSION_ID=' /etc/os-release 2>/dev/null | head -n1 | cut -d= -f2- | tr -d '"')"
            osinfo[os]="${_os_name}${_os_ver:+ $_os_ver}"
        fi
    elif [[ -r /etc/redhat-release ]]; then
        osinfo[os]="$(cat /etc/redhat-release 2>/dev/null)"
    fi
    osinfo[proc]=$(ps -e 2>/dev/null | wc -l | tr -d ' ')
    local tmpuc=""
    if command -v loginctl >/dev/null 2>&1; then
        tmpuc="$(loginctl list-users --no-legend 2>/dev/null | awk 'NF{c++} END{print c+0}')"
        [[ "$tmpuc" -gt 0 ]] && osinfo[user]="$tmpuc"
    elif [[ "$(uname -s)" == "Darwin" ]]; then
        tmpuc="$(stat -f '%Su' /dev/console 2>/dev/null | wc -l | tr -d ' ')"
        [[ "$tmpuc" -gt 0 ]] && osinfo[user]="$tmpuc"
    else
        tmpuc="$(who 2>/dev/null | wc -l | tr -d ' ')"
        [[ "$tmpuc" -gt 0 ]] && osinfo[user]="$tmpuc"
    fi
    if [[ "${virt_type}" =~ ^(docker|podman|lxc|lxd|systemd-nspawn|container)$ ]] && [[ "$(ps -p 1 -o comm= 2>/dev/null)" != "systemd" ]]; then
        osinfo[svcr]=""
        osinfo[svct]=""
    elif command -v systemctl >/dev/null 2>&1; then
        osinfo[svcr]=$(systemctl list-units --type=service --state=running 2>/dev/null | grep '\.service' | wc -l | tr -d ' ')
        osinfo[svct]=$(systemctl list-unit-files --type=service 2>/dev/null | grep '\.service' | wc -l | tr -d ' ')
    elif command -v rc-service >/dev/null 2>&1; then
        osinfo[svcr]=$(rc-service -r 2>/dev/null | wc -l | tr -d ' ')
        osinfo[svct]=$(rc-service -l 2>/dev/null | wc -l | tr -d ' ')
    elif [[ "$(uname -s)" == "Darwin" ]] && command -v launchctl >/dev/null 2>&1; then
        osinfo[svcr]=$(launchctl list 2>/dev/null | tail -n +2 | wc -l | tr -d ' ')
        osinfo[svct]="${osinfo[svcr]}"
    fi
    local osloc=""
    if command -v localectl >/dev/null 2>&1; then
        osloc="$(timeout 2 localectl status 2>/dev/null | awk -F= '/System Locale/ {print $2}' | head -n1)"
    fi
    if [[ -z "$osloc" && -r /etc/locale.conf ]]; then
        osloc="$(grep -E '^(LANG|LC_CTYPE)=' /etc/locale.conf 2>/dev/null | head -n1 | cut -d= -f2)"
    fi
    if [[ -z "$osloc" && -r /etc/default/locale ]]; then
        osloc="$(grep -E '^(LANG|LC_CTYPE)=' /etc/default/locale 2>/dev/null | head -n1 | cut -d= -f2)"
    fi
    if [[ -z "$osloc" ]]; then
        osloc="$(locale 2>/dev/null | awk -F= '/^LANG=/ {print $2}')"
    fi
    osloc="${osloc%\"}"
    osloc="${osloc#\"}"
    if [[ -z "$osloc" || "$osloc" == "C" || "$osloc" == "POSIX" ]]; then
        osinfo[lang]="C"
        osinfo[charset]="UTF-8"
    else
        osinfo[lang]="${osloc%%.*}"
        osinfo[charset]="${osloc#*.}"
        [[ "${osinfo[charset]}" == "$osloc" ]] && osinfo[charset]="UTF-8"
    fi
    osinfo[tz]=""
    if command -v timedatectl >/dev/null 2>&1; then
        local tmptz="$(timeout 2 timedatectl show -p Timezone --value 2>/dev/null)"
        [[ -n "$tmptz" ]] && osinfo[tz]="$tmptz "
    fi
    if [[ -z "${osinfo[tz]}" && -r /etc/timezone ]]; then
        osinfo[tz]="$(tr -d '\r\n' </etc/timezone) "
    fi
    if [[ -z "${osinfo[tz]}" && -L /etc/localtime ]]; then
        osinfo[tz]="$(readlink -f /etc/localtime 2>/dev/null | sed 's|.*/zoneinfo/||') "
    fi
    osinfo[tz_abbr]="$(date +%Z 2>/dev/null)"
    osinfo[tz_offset]="$(date +%z 2>/dev/null)"
    declare -gA meminfo
    case "${virt_type}" in
        kvm)
            if lsmod 2>/dev/null | grep -q '^virtio_balloon'; then
                meminfo[balloon]=1
            else
                meminfo[balloon]=0
            fi
            if [[ -r /sys/kernel/mm/ksm/run ]] && [[ "$(cat /sys/kernel/mm/ksm/run)" == "1" ]]; then
                meminfo[ksm]=1
            else
                meminfo[ksm]=0
            fi
            ;;
        lxc)
            meminfo[neighbor]=$(ls /sys/devices/virtual/block 2>/dev/null | grep -c '^dm')
            ;;
    esac
    declare -gA diskinfo
    local _df_total _df_used _df_avail _df_pused _df_pavail
    read -r _df_total _df_used _df_avail _df_pused _df_pavail < <(df -B1 -P 2>/dev/null | awk '
        BEGIN {
            skip["tmpfs"]; skip["devtmpfs"]; skip["udev"]; skip["overlay"]; skip["shm"]
            skip["cgroup"]; skip["cgroup2"]; skip["proc"]; skip["sysfs"]; skip["debugfs"]
            skip["tracefs"]; skip["securityfs"]; skip["pstore"]; skip["autofs"]; skip["mqueue"]
            skip["hugetlbfs"]; skip["configfs"]; skip["rpc_pipefs"]; skip["binfmt_misc"]
        }
        NR > 1 {
            fs = $1
            if (fs in skip || fs ~ /^fuse\./) next
            if (!(fs in seen)) {
                seen[fs] = 1
                T += ($2 + 0); U += ($3 + 0); A += ($4 + 0)
            }
        }
        END {
            if (T > 0) printf "%.0f %.0f %.0f %d %d\n", T, U, A, int(U*100/T), int(A*100/T)
        }
    ')
    if [[ -n "$_df_total" && "$_df_total" -gt 0 ]]; then
        diskinfo[total]="$_df_total"
        diskinfo[used]="$_df_used"
        diskinfo[avail]="$_df_avail"
        diskinfo[p_used]="$_df_pused"
        diskinfo[p_avail]="$_df_pavail"
    fi
    local ridx=0
    if [[ -r /proc/mdstat ]]; then
        while read -r line; do
            if [[ "$line" =~ ^(md[0-9]+)[[:space:]]*:[[:space:]]*active[[:space:]]+([a-z0-9]+)[[:space:]]+(.*)$ ]]; then
                ((ridx++))
                local rname="${BASH_REMATCH[1]}"
                local rlevel="${BASH_REMATCH[2]}"
                local rdevs="${BASH_REMATCH[3]}"
                rlevel="${rlevel^^}"
                rdevs="$(awk '{for(i=1;i<=NF;i++) if ($i ~ /\[[0-9]+\]/) printf "%s ", $i}' <<<"$rdevs")"
                rdevs="${rdevs% }"
                diskinfo["raid$ridx.name"]="$rname"
                diskinfo["raid$ridx.level"]="$rlevel"
                diskinfo["raid$ridx.devs"]="$rdevs"
                diskinfo["raid$ridx.mount"]="$(get_md_mount "$rname")"
            fi
        done < /proc/mdstat
    fi
    diskinfo[raid_count]="$ridx"
    diskinfo[testdir]="${work_dir%/*}"
    diskinfo[testdev]=$(df --output=source "$work_dir" | awk 'NR==2')
    diskinfo[testdev_type]=$(detect_testdev_type "${diskinfo[testdev]}")
    diskinfo[testdev]="${diskinfo[testdev]#/dev/}"
    if [[ "${diskinfo[testdev_type]}" == RAID* ]]; then
        diskinfo[testdev_members]=$(get_testdev_members_from_diskinfo "${diskinfo[testdev]}")
        diskinfo[testdev_mount]=$(get_testdev_mount_from_diskinfo "${diskinfo[testdev]}")
    fi
}
############ 以上内容为HQ预处理部分 ############

function load_hardwarequality(){
    local script="$work_dir/BenchOs$hardwarequality_script"
    if [[ ! -s "$script" ]]; then
        curl -fsSL "$hardwarequality_script_url" -o "$script.part" || return
        mv "$script.part" "$script"
    fi
}

function run_HardwareQuality(){
    local params=""
    [[ "$run_hardware_quality_test" =~ ^[Ff]$ ]] && params=" -F"
    [[ "$run_hardware_quality_test" =~ ^[Vv]$ ]] && params=" -V"
    load_hardwarequality || return
    pre_fetch_info # HQ预处理
    payload=$(declare -p osinfo meminfo diskinfo) # HQ预处理
    chroot_run "env NQENV=$(printf '%q' "$payload") bash $hardwarequality_script $opt_lang $params -y -o /result/$hardware_quality_json_filename" # HQ预处理
}


function load_ipquality(){
    local script="$work_dir/BenchOs$ipquality_script"
    if [[ ! -s "$script" ]]; then
        curl -fsSL "$ipquality_script_url" -o "$script.part" || return
        mv "$script.part" "$script"
    fi
}

function run_ip_quality(){
    load_ipquality || return
    chroot_run bash "$ipquality_script" $opt_ipv $opt_lang -y -o /result/$ip_quality_json_filename
}

function load_netquality(){
    local script="$work_dir/BenchOs$netquality_script"
    if [[ ! -s "$script" ]]; then
        curl -fsSL "$netquality_script_url" -o "$script.part" || return
        mv "$script.part" "$script"
    fi
}

function run_net_quality(){
    local params=""
    [[ "$run_net_quality_test" =~ ^[Ll]$ ]] && params=" -L"
    load_netquality || return
    chroot_run bash "$netquality_script" $opt_ipv $opt_lang $params -y -o /result/$net_quality_json_filename
}

function run_net_trace(){
    load_netquality || return
    chroot_run bash "$netquality_script" $opt_ipv $opt_lang -R -n -S 123 -o /result/$backroute_trace_json_filename
}

uploadAPI="https://nodequality.org/api/v1/record"
function upload_result(){
    local report_url
    chroot_run zip -j - "/result/*" > "$work_dir/result.zip" || return
    report_url=$(base64 "$work_dir/result.zip" | curl -fsS --data-binary @- "$uploadAPI") || return
    [[ -n "$report_url" ]] || return 1
    printf '\n%s%s\n\n' "$(L report_link)" "$report_url"
}

function post_cleanup(){
    chroot_run umount -R /dev &> /dev/null
    clear_mount

    post_check_mount || return 1

    rm -rf $work_dir/BenchOs

    if [[ "$work_dir" == *"nodequality"* ]]; then
        rm -rf "${work_dir}"/
    else
        echo "$(L err01)"
        return 1
    fi
}

function sig_cleanup(){
    local status="${1:-$?}"
    trap '' INT TERM SIGHUP EXIT
    _green_bold "$(L cleanup)"
    post_cleanup || status=1
    exit "$status"
}

function post_check_mount(){
    if mount | grep "nodequality$current_time" ; then
        echo "$(L clean_fail)" | tee "$work_dir/error.log" >&2
        return 1
    fi
}


function ask_question(){
    local yellow='\033[1;33m'  # Set yellow color
    local reset='\033[0m'      # Reset to default color

    echo -en "${yellow}$(L ask_hq)${reset}"
    read run_hardware_quality_test
    run_hardware_quality_test=${run_hardware_quality_test:-y}

    echo -en "${yellow}$(L ask_iq)${reset}"
    read run_ip_quality_test
    run_ip_quality_test=${run_ip_quality_test:-y}

    echo -en "${yellow}$(L ask_nq)${reset}"
    read run_net_quality_test
    run_net_quality_test=${run_net_quality_test:-y}

    echo -en "${yellow}$(L ask_bt)${reset}"
    read run_net_trace_test
    run_net_trace_test=${run_net_trace_test:-y}
}

function main(){
    trap 'sig_cleanup 130' INT
    trap 'sig_cleanup 143' TERM
    trap 'sig_cleanup 129' SIGHUP
    trap 'sig_cleanup' EXIT

    start_ascii

    ask_question

    _green_bold "$(L cleanup_before)"
    pre_init
    pre_cleanup
    _green_bold "$(L loadbench)"
    load_bench_os

    load_part
    load_3rd_program

    _green_bold "$(L basicinfo)"

    result_directory=$work_dir/BenchOs/result
    mkdir -p $result_directory
    run_header > $result_directory/$header_info_filename

    if [[ "$run_hardware_quality_test" =~ ^[YyFfVv]$ ]]; then
        _green_bold "$(L run_hq)"
        run_HardwareQuality | tee $result_directory/$hardware_quality_filename
    fi

    if [[ "$run_ip_quality_test" =~ ^[Yy]$ ]]; then
        _green_bold "$(L run_iq)"
        run_ip_quality | tee $result_directory/$ip_quality_filename
    fi

    if [[ "$run_net_quality_test" =~ ^[YyLl]$ ]]; then
        _green_bold "$(L run_nq)"
        run_net_quality | tee $result_directory/$net_quality_filename
    fi

    if [[ "$run_net_trace_test" =~ ^[Yy]$ ]]; then
        _green_bold "$(L run_bt)"
        run_net_trace | tee $result_directory/$backroute_trace_filename
    fi

    upload_result
    local status=$?
    trap '' INT TERM SIGHUP EXIT
    _green_bold "$(L cleanup_after)"
    post_cleanup || status=1
    exit "$status"
}

get_opts "$@"
main
