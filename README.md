# NodeQuality

在轻量级 chroot 沙箱（BenchOS）中运行 VPS 综合体检脚本，自动汇总结果并生成 [nodequality.org](https://nodequality.org) 在线报告。

本仓库基于 [LloydAsp/NodeQuality](https://github.com/LloydAsp/NodeQuality) 维护修改，配套报告与 API 服务源码开源在 [ningyvu/TcpQuality-report](https://github.com/ningyvu/TcpQuality-report)。

## 使用方法

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/ningyvu/NodeQuality/main/NodeQuality.sh)
```

常用参数：
- `-4` / `-6`：仅测试 IPv4 / 仅测试 IPv6
- `-E`：英文输出
- `-d <dir>`：指定临时工作目录

## 特性与分叉说明

- **沙箱隔离，无痕测试**：在临时 Debian rootfs（BenchOS）内通过 `chroot` 运行所有依赖与测试，结束后自动卸载挂载点并清理临时目录，不污染宿主机环境。
- **宿主机信息透传**：在进入 BenchOS 前预先采集宿主机发行版、虚拟化/容器环境、进程与服务数、区域设置与时区、磁盘总量及 RAID 信息并通过 `NQENV` 传入，避免读取到 BenchOS 容器内默认值。
- **全自建组件与接口**（AGPL-3.0 协议分叉，无赞助商广告与第三方上报）：
  - 硬件质量：[ningyvu/HardwareQuality](https://github.com/ningyvu/HardwareQuality)
  - IP 质量：[ningyvu/IPQuality](https://github.com/ningyvu/IPQuality)（基础 GeoIP 与风控库接入自建 `nodequality.org/api/v1/ipinfo`）
  - 网络质量与回程路由：[ningyvu/NetQuality](https://github.com/ningyvu/NetQuality)（国内单线程测速接入 [ningyvu/TcpQuality](https://github.com/ningyvu/TcpQuality)，回程使用 `NextTrace v1.7.7`，自动适配 `amd64`/`arm64`）
- **在线报告与导出**：上传至 [nodequality.org](https://nodequality.org)，按「全部 / 基本信息 / IP 质量 / 网络质量 / 回程路由」分栏展示，支持终端原色渲染、纯文本复制、SVG 导出及 NodeSeek 原生格式复制。

## 沙箱化流程

1. 拉取对应架构的 BenchOS 最小 Debian rootfs，挂载 `/proc`、`/sys`、`/dev` 并同步 DNS 配置。
2. 在宿主机预采集系统与磁盘元数据，安装 `NextTrace` 后依次运行硬件、IP、网络质量及三网回程检测。
3. 打包结果上传至 `https://nodequality.org/api/v1/record` 获取报告链接，最后卸载挂载并彻底删除临时目录。

## 致谢

- 感谢上游项目 [LloydAsp/NodeQuality](https://github.com/LloydAsp/NodeQuality) 提供的 BenchOS 沙箱测试框架与设计思路。
- 感谢 [xykt](https://github.com/xykt) 原先在 AGPL-3.0 协议下开源的 `HardwareQuality` / `IPQuality` / `NetQuality` 脚本基础（本套分叉均基于变更协议前的 AGPL-3.0 版本独立维护）。
- 感谢 [NextTrace](https://github.com/nxtrace/NTrace-core) 项目组提供的回程路由追踪工具与 API。
- 感谢 [融合怪脚本 (spiritLHLS/ecs)](https://github.com/spiritLHLS/ecs) 提供的相关基准参考。
