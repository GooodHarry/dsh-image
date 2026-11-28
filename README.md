# DSH Docker 镜像

用 Docker Compose 在本机或可信局域网内运行 DeepSeek DSH Web。本仓库提供构建配置，不发布预构建镜像。镜像基于 `node:24-trixie`，默认安装 DSH `0.2.2-rc.5`，并内置 `pnpm` 和 Bun。在运行中的容器里可用 `docker compose exec dsh bun --version` 验证 Bun。

## 启动

安装 Docker 和 Docker Compose v2，然后运行：

```sh
git clone https://github.com/GooodHarry/dsh-image.git
cd dsh-image
mkdir -p "$HOME/workspace/dsh_home/workspace" "$HOME/workspace/dsh_home/dsh-data"
docker compose up -d --build
```

默认访问地址是 `http://127.0.0.1:3080/`。若从局域网设备访问，把下面的示例 IP 换成宿主机的实际局域网 IP：

```sh
DSH_LAN_IP=192.168.1.50 docker compose up -d
```

`DSH_LAN_IP` 用于生成登录地址和设置可信主机；它不限制端口暴露范围。Compose 将 `3080` 发布到宿主机所有 IPv4 网卡。只想允许本机连接时，将 `compose.yaml` 中的 `0.0.0.0:3080:3080` 改为 `127.0.0.1:3080:3080`。默认使用 HTTP，不要直接暴露到公网。

## 登录

在仓库目录运行：

```sh
docker compose logs --no-color --no-log-prefix dsh | grep '^dsh web: http' | tail -n 1
```

在浏览器中打开 `dsh web:` 后面的完整 URL。直接打开不带凭证的地址可能返回 `401 Unauthorized`；容器重启后若需要重新登录，用日志里的最新链接。登录链接含凭证，不要分享。

## 数据目录

| 宿主机路径 | 容器路径 | 用途 |
| --- | --- | --- |
| `~/workspace/dsh_home/workspace` | `/workspace` | 项目文件 |
| `~/workspace/dsh_home/dsh-data` | `/home/node/.dsh` | 配置、会话和插件 |

在 DSH 网页里添加或创建工作区时，选 `/workspace` 或其子目录，不要选 `/home/node`。这两个挂载目录要提前创建，并且容器用户 `node` 必须有写权限。`dsh-data` 可能含凭证，不要提交到 Git。

## 升级与插件

在仓库目录的 `.env` 中设置 `DSH_VERSION` 和 `DSH_LAN_IP`，再执行 `docker compose up -d --build`。重建会复用宿主机目录；升级前请备份 `dsh-data`，因为新版不一定兼容旧配置和插件。

如需安装 Web profile 的插件，在容器内执行（先确认信任插件来源）：

```sh
docker compose exec dsh dsh plugin --profile web add @ace-zone/dsh-market
```
