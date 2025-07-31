#!/bin/bash

# 网络管理器GUI RPM打包脚本
# 将程序及其依赖打包成标准的RPM安装包

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR"
RPM_BUILD_DIR="$SCRIPT_DIR/rpm_build"
APP_NAME="network_manager_gui"
PACKAGE_NAME="network-manager-gui"
VERSION="1.0.0"
RELEASE="1"
ARCH="x86_64"

echo "开始构建RPM包: $PACKAGE_NAME-$VERSION-$RELEASE.$ARCH.rpm"

# 清理之前的构建
rm -rf "$RPM_BUILD_DIR"
mkdir -p "$RPM_BUILD_DIR"

# 创建RPM构建目录结构
mkdir -p "$RPM_BUILD_DIR/BUILD"
mkdir -p "$RPM_BUILD_DIR/BUILDROOT"
mkdir -p "$RPM_BUILD_DIR/RPMS"
mkdir -p "$RPM_BUILD_DIR/SOURCES"
mkdir -p "$RPM_BUILD_DIR/SPECS"
mkdir -p "$RPM_BUILD_DIR/SRPMS"

# 创建临时安装目录
INSTALL_DIR="$RPM_BUILD_DIR/BUILDROOT/$PACKAGE_NAME-$VERSION-$RELEASE.$ARCH"
mkdir -p "$INSTALL_DIR/opt/netmanager"
mkdir -p "$INSTALL_DIR/opt/netmanager/lib"
mkdir -p "$INSTALL_DIR/opt/netmanager/resources"
mkdir -p "$INSTALL_DIR/usr/share/applications"

# 复制可执行文件
echo "复制可执行文件..."
cp "$BUILD_DIR/$APP_NAME" "$INSTALL_DIR/opt/netmanager/"

# 获取依赖库列表
echo "分析依赖库..."
DEPS=$(ldd "$BUILD_DIR/$APP_NAME" | grep "=>" | awk '{print $3}' | grep -v "not found" | sort | uniq)

# 复制依赖库
echo "复制依赖库..."
for lib in $DEPS; do
    if [ -f "$lib" ]; then
        echo "复制: $lib"
        cp "$lib" "$INSTALL_DIR/opt/netmanager/lib/"
    fi
done

# 修改可执行文件的RPATH，使其使用相对路径
echo "修改可执行文件的库路径..."
if command -v patchelf >/dev/null 2>&1; then
    patchelf --set-rpath '$ORIGIN/lib' "$INSTALL_DIR/opt/netmanager/$APP_NAME"
    echo "使用patchelf设置RPATH成功"
else
    echo "警告: patchelf未安装，将使用启动脚本设置库路径"
fi

# 复制资源文件
echo "复制资源文件..."
cp -r "$BUILD_DIR/resources"/* "$INSTALL_DIR/opt/netmanager/resources/"

# 创建启动脚本
echo "创建启动脚本..."
cat > "$INSTALL_DIR/opt/netmanager/run.sh" << 'EOF'
#!/bin/bash

# 网络管理器GUI启动脚本
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 设置库路径（如果patchelf未使用）
export LD_LIBRARY_PATH="$SCRIPT_DIR/lib:$LD_LIBRARY_PATH"

# 设置Qt插件路径
export QT_PLUGIN_PATH="$SCRIPT_DIR/lib/qt5/plugins"

# 启动程序
exec "$SCRIPT_DIR/network_manager_gui" "$@"
EOF

chmod +x "$INSTALL_DIR/opt/netmanager/run.sh"

# 创建桌面快捷方式
echo "创建桌面快捷方式..."
cat > "$INSTALL_DIR/usr/share/applications/network-manager-gui.desktop" << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=网络连接管理器
Name[en]=Network Connection Manager
Comment=Linux网络连接管理器
Comment[en]=Linux Network Connection Manager
Exec=/opt/netmanager/run.sh
Icon=/opt/netmanager/resources/logo.png
Terminal=false
Categories=System;Network;
Keywords=network;connection;manager;gui;
EOF

# 创建命令行快捷方式
mkdir -p "$INSTALL_DIR/usr/local/bin"
ln -sf "/opt/netmanager/run.sh" "$INSTALL_DIR/usr/local/bin/network-manager-gui"

# 创建RPM spec文件
echo "创建RPM spec文件..."
cat > "$RPM_BUILD_DIR/SPECS/$PACKAGE_NAME.spec" << EOF
Name:           $PACKAGE_NAME
Version:        $VERSION
Release:        $RELEASE
Summary:        Linux网络连接管理器GUI
License:        GPLv3
URL:            https://github.com/btwise/network-manager-gui
BuildArch:      $ARCH
AutoReqProv:    no

%description
Linux网络连接管理器GUI是一个基于Qt5的图形界面工具，用于管理Linux系统的网络连接。
支持以太网、WiFi、VPN等多种网络连接类型的管理和配置。

%files
%defattr(-,root,root,-)
/opt/netmanager/
/usr/local/bin/network-manager-gui
/usr/share/applications/network-manager-gui.desktop

%post
# 安装后脚本
echo "网络管理器GUI安装完成！"
echo "可以通过以下方式启动程序："
echo "1. 桌面快捷方式"
echo "2. 命令行: network-manager-gui"
echo "3. 直接运行: /opt/netmanager/run.sh"

%preun
# 卸载前脚本
echo "正在卸载网络管理器GUI..."

%postun
# 卸载后脚本
if [ \$1 -eq 0 ]; then
    echo "网络管理器GUI卸载完成！"
fi

%changelog
* $(date '+%a %b %d %Y') $(whoami) <$(whoami)@$(hostname)>
- 初始版本 $VERSION
- 支持网络连接管理
- 支持多种网络类型
- 图形化配置界面
EOF

# 创建RPM包
echo "构建RPM包..."
cd "$RPM_BUILD_DIR"
rpmbuild --define "_topdir $RPM_BUILD_DIR" -bb SPECS/$PACKAGE_NAME.spec

# 复制生成的RPM包到项目目录
RPM_FILE=$(find RPMS -name "*.rpm" | head -1)
if [ -n "$RPM_FILE" ]; then
    cp "$RPM_FILE" "$SCRIPT_DIR/"
    echo "RPM包已创建: $SCRIPT_DIR/$(basename $RPM_FILE)"
else
    echo "错误: 未找到生成的RPM文件"
    exit 1
fi

# 清理构建目录
echo "清理构建目录..."
rm -rf "$RPM_BUILD_DIR"

echo "RPM包构建完成！"
echo "安装方法: sudo rpm -ivh $(basename $RPM_FILE)"
echo "卸载方法: sudo rpm -e $PACKAGE_NAME" 