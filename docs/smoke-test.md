修改 `smoke-test.yml` 后的 7 个工作流前后接力关系如下：

| 接力层级 | 工作流文件 | 上游触发条件（谁触发它） | 下游工作流（它触发谁） | 说明 |
| --- | --- | --- | --- | --- |
| **起点 (0)** | `build.yml` | 推送 `main`（排除其他 6 个 yml 和 `.md`） / 手动 | `sync-acr.yml`、`sshd-smoke-test.yml`、`smoke-test.yml` | 构建 OCI 镜像并推送至 GHCR |
| **第 1 层** | `sync-acr.yml` | `build.yml` 成功后 / 手动 | 无（终点） | 与测试并行，同步镜像到阿里云 ACR |
| **第 1 层** | `sshd-smoke-test.yml` | `build.yml`（`main`）成功后 / 手动 | 无（终点） | **变化**：不再阻塞下游，独立做 SSH 冒烟 |
| **第 1 层** | `smoke-test.yml` | `build.yml` 成功后 / 手动 | `bib-qemu-test.yml`、`upgrade-smoke-test.yml` | **变化**：提至第 1 层，与 SSH 测试并行 |
| **第 2 层** | `bib-qemu-test.yml` | `smoke-test.yml` 成功后 / 修改本文件 / 手动 | 无（终点） | 磁盘安装与 QEMU 启动测试 |
| **第 2 层** | `upgrade-smoke-test.yml` | `smoke-test.yml` 成功后 / 修改本文件 / 手动 | `build-vmdk-release.yml` | 升级与数据持久化测试，为发版把关 |
| **第 3 层** | `build-vmdk-release.yml` | `upgrade-smoke-test.yml` 成功后 / 修改本文件 / 手动 | 无（终点） | 处于第 3 层上限内，可被正常自动激活 |

整条链路的结构变为：

```text
build.yml
 ├──▶ sync-acr.yml
 ├──▶ sshd-smoke-test.yml
 └──▶ smoke-test.yml
       ├──▶ bib-qemu-test.yml
       └──▶ upgrade-smoke-test.yml
             └──▶ build-vmdk-release.yml  (第 3 层，符合 GitHub 嵌套限制)

```
