# Linux 网络管理器 GUI

一个基于 Qt5 的 Linux 网络连接管理器图形界面工具，提供直观的网络连接管理和配置功能。

## 📋 项目概述

Linux 网络管理器 GUI 是一个现代化的网络管理工具，专为 Linux 系统设计。它提供了类似 Windows 网络设置界面的用户体验，支持多种网络连接类型的管理和配置。

### 🎯 主要功能

- **网络连接管理**: 查看和管理所有网络接口
- **连接状态监控**: 实时显示网络连接状态
- **网络配置**: 支持 IPv4/IPv6 配置
- **高级功能**: 支持 Bond、Bridge 等高级网络配置
- **诊断工具**: 内置网络诊断功能
- **路由管理**: 查看和管理系统路由表

## 🏗️ 技术架构

### 核心技术栈

- **GUI 框架**: Qt5 (Widgets, Core, Network, DBus)
- **权限管理**: polkit-qt5 (图形化权限提升)
- **网络管理**: NetworkManager API
- **构建系统**: qmake + Makefile
- **打包**: RPM 包管理系统

### 项目结构

```
linux-tools/
├── mainwindow.cpp/h          # 主窗口实现
├── networkcardwidget.cpp/h   # 网络卡片组件
├── networkinfo.cpp/h         # 网络信息管理
├── networkcontrol.cpp/h      # 网络控制逻辑
├── resources/                # 图标和资源文件
├── *.ui                      # Qt Designer UI 文件
├── Makefile                  # 构建配置
├── build_rpm.sh             # RPM 打包脚本
└── README.md                # 项目文档
```

## 🎨 界面设计特点

### 设计理念

- **Windows 风格**: 参考 Windows 网络设置界面设计
- **直观易用**: 卡片式布局，信息层次清晰
- **响应式设计**: 支持多种视图模式（大图标、小图标、列表）
- **统一图标**: 使用 `resources/logo.png` 作为应用图标

### 界面组件

- **顶部导航**: 路径显示和搜索功能
- **工具栏**: 常用操作按钮（禁用、诊断、重命名等）
- **视图切换**: 支持三种视图模式切换
- **网络卡片**: 显示网络连接信息的卡片组件
- **状态栏**: 显示选中项目统计信息

## 🔧 技术实现细节

### 网络管理实现

```cpp
// 网络信息获取
class NetworkInfo : public QObject {
    Q_OBJECT
public:
    void refreshNetworkList();
    QList<NetworkDevice> getDevices();
    
signals:
    void networkListUpdated();
    void networkError(const QString &error);
};
```

### 权限管理

使用 polkit-qt5 实现图形化权限提升：

```cpp
// 权限检查
PolkitQt1::Authority::Result result = 
    PolkitQt1::Authority::instance()->checkAuthorizationSync(
        "org.freedesktop.NetworkManager.settings.modify.system",
        PolkitQt1::UnixProcessSubject(getpid()),
        PolkitQt1::Authority::AllowUserInteraction);
```

### 自包含打包

项目支持创建自包含的 RPM 包，包含所有依赖库：

```bash
# 构建 RPM 包
make rpm

# 安装包
sudo rpm -ivh network-manager-gui-1.0.0-1.x86_64.rpm
```

## 🖥️ 系统要求

### 最低要求

- **操作系统**: Linux (OpenEuler, CentOS, RHEL, Fedora)
- **架构**: x86_64
- **内存**: 512MB RAM
- **存储**: 50MB 可用空间

### 已通过的系统测试环境
- **OpenEuler Linux/REHL**

### 依赖库

- **Qt5**: Qt5Core, Qt5Gui, Qt5Widgets, Qt5Network, Qt5DBus
- **polkit-qt5**: 图形化权限管理
- **系统库**: glibc, glib, dbus, systemd

## 📦 安装方法

### 方法一：RPM 包安装（推荐）

```bash
# 下载 RPM 包
wget https://github.com/btwise/linux-netmanager/releases/download/v1.0.0/network-manager-gui-1.0.0-1.x86_64.rpm

# 安装
sudo rpm -ivh network-manager-gui-1.0.0-1.x86_64.rpm

# 启动程序
network-manager-gui
```

### 方法二：源码编译

```bash
# 克隆仓库
git clone https://github.com/btwise/linux-netmanager.git
cd linux-netmanager

# 安装依赖
sudo yum install -y qt5-qtbase-devel qt5-qtbase-gui polkit-qt5-devel

# 编译
make

# 运行
./network_manager_gui
```

### 方法三：构建 RPM 包

```bash
# 克隆仓库
git clone https://github.com/btwise/linux-netmanager.git
cd linux-netmanager

# 构建 RPM 包
make rpm

# 安装生成的 RPM 包
sudo rpm -ivh network-manager-gui-1.0.0-1.x86_64.rpm
```

## 🚀 使用方法

### 启动程序

```bash
# 命令行启动
network-manager-gui

# 或直接运行
/opt/netmanager/run.sh

# 桌面快捷方式
# 在应用程序菜单中找到"网络管理器GUI"
```

### 主要操作

1. **查看网络连接**: 程序启动后自动显示所有网络接口
2. **查看连接状态**: 点击网络卡片查看详细信息
3. **配置网络**: 右键菜单选择"更改此连接的设置"
4. **诊断网络**: 选择网络后点击"诊断这个连接"
5. **切换视图**: 使用视图切换按钮选择不同显示模式

## 📸 界面截图

### 主界面
![主界面截图](screenshots/main-window.jpg)
*网络管理器 GUI 主界面，显示所有网络连接*

### 网络状态
![网络状态截图](screenshots/network_status.jpg)
*网络连接状态界面，显示当网络连接的状态，仿WINDOWS风格*

### 网络详情
![网络详情截图](screenshots/network-details.jpg)
*网络连接详细信息对话框*

### 网络属性
![网络属性截图](screenshots/network_property.jpg)

### 网络配置
![网络配置截图](screenshots/network-config.jpg)
*IPv4 网络配置界面*

### 高级配置
![高级配置截图](screenshots/advanced-config.jpg)
*多IP等高级网络配置*

### 绑定配置
![多网卡绑定截图](screenshots/bond_config.jpg)
*多网卡绑定为bond0*

### 桥接配置
![多网卡桥接截图](screenshots/bridge_config.jpg)
*多网卡桥接为br0*

### 路由管理
![全局路由管理截图](screenshots/route_config.jpg)
*路由管理*


## 🛠️ 开发指南

### 构建环境设置

```bash
# 安装开发依赖
sudo yum install -y \
    qt5-qtbase-devel \
    qt5-qtbase-gui \
    polkit-qt5-devel \
    rpm-build \
    patchelf

# 配置 Git
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

### 开发工作流

```bash
# 1. 获取最新代码
git pull origin main

# 2. 编译项目
make clean
make

# 3. 测试运行
./network_manager_gui

# 4. 构建 RPM 包
make rpm

# 5. 提交更改
git add .
git commit -m "描述你的更改"
git push origin main
```

### 代码结构说明

- **mainwindow.cpp**: 主窗口逻辑，UI 事件处理
- **networkcardwidget.cpp**: 网络卡片组件，自定义绘制
- **networkinfo.cpp**: 网络信息获取和管理
- **networkcontrol.cpp**: 网络控制操作实现
- **resources.qrc**: Qt 资源文件，管理图标等资源

## 🔍 故障排除

### 常见问题

**Q: 程序启动时提示权限错误**
```bash
# 解决方案：确保 polkit 服务正常运行
sudo systemctl status polkit
```

**Q: 网络信息无法获取**
```bash
# 解决方案：检查 NetworkManager 服务
sudo systemctl status NetworkManager
```

**Q: 界面显示异常**
```bash
# 解决方案：检查 Qt 环境
export QT_DEBUG_PLUGINS=1
./network_manager_gui
```

**Q: RPM 安装失败**
```bash
# 解决方案：检查依赖
rpm -qpR network-manager-gui-1.0.0-1.x86_64.rpm
```

## 📝 更新日志

### v1.0.0 (2024-07-31)

- ✨ 初始版本发布
- 🎨 实现 Windows 风格界面设计
- 🔧 支持多种网络连接类型
- 📦 提供自包含 RPM 包
- 🛠️ 集成网络诊断功能
- 🔐 图形化权限管理

## 🤝 贡献指南

欢迎提交 Issue 和 Pull Request！

### 贡献流程

1. Fork 本仓库
2. 创建功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建 Pull Request

### 代码规范

- 遵循 Qt 编码规范
- 使用有意义的变量和函数名
- 添加适当的注释
- 确保代码通过编译和测试

## 📄 许可证

本项目采用 GPLv3 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情。

## 👥 作者

- **btwise** - *初始开发* - [GitHub](https://github.com/btwise)

## 🙏 致谢

- Qt 开发团队提供的优秀框架
- NetworkManager 项目提供的网络管理 API
- OpenEuler 社区的支持和反馈

---

**注意**: 本项目需要 root 权限来修改网络配置。请确保在受信任的环境中使用。

**支持**: 如有问题，请在 [GitHub Issues](https://github.com/btwise/linux-netmanager/issues) 中提交。

# 【Debian/Ubuntu/Deepin 环境依赖安装】
# 推荐在非RHEL环境下使用如下命令安装所有编译和主题适配依赖：
#
# sudo apt update
# sudo apt install -y build-essential qtbase5-dev qtbase5-dev-tools qt5-qmake qttools5-dev-tools libpolkit-qt5-1-dev pkg-config qt5-gtk-platformtheme libpolkit-qt5-1-dev
#
# 如需主题自动适配浅色/深色，建议在 ~/.profile 或 ~/.zshrc 中加入：
# export QT_QPA_PLATFORMTHEME=gtk3
#
# 编译运行：
# /usr/lib/qt5/bin/qmake
# make -j$(nproc)
# ./network_manager_gui
#
