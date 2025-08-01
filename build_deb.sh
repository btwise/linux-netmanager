#!/bin/bash

# 网络管理器GUI DEB打包脚本
# 将程序及其依赖打包成标准的DEB安装包

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="$SCRIPT_DIR"
DEB_BUILD_DIR="$SCRIPT_DIR/deb_build"
APP_NAME="network_manager_gui"
PACKAGE_NAME="network-manager-gui"
VERSION="1.0.0"
RELEASE="1"
ARCH="amd64"

echo "开始构建DEB包: ${PACKAGE_NAME}_${VERSION}-${RELEASE}_${ARCH}.deb"

# 清理之前的构建
rm -rf "$DEB_BUILD_DIR"
mkdir -p "$DEB_BUILD_DIR"

# 检查可执行文件是否存在
if [ ! -f "$BUILD_DIR/$APP_NAME" ]; then
    echo "错误: 可执行文件 $APP_NAME 不存在，请先编译程序"
    exit 1
fi

# 创建DEB构建目录结构
PACKAGE_DIR="$DEB_BUILD_DIR/${PACKAGE_NAME}_${VERSION}-${RELEASE}_${ARCH}"
mkdir -p "$PACKAGE_DIR/DEBIAN"
mkdir -p "$PACKAGE_DIR/opt/netmanager"
mkdir -p "$PACKAGE_DIR/opt/netmanager/lib"
mkdir -p "$PACKAGE_DIR/opt/netmanager/resources"
mkdir -p "$PACKAGE_DIR/usr/share/applications"
mkdir -p "$PACKAGE_DIR/usr/local/bin"

# 复制可执行文件
echo "复制可执行文件..."
cp "$BUILD_DIR/$APP_NAME" "$PACKAGE_DIR/opt/netmanager/"

# 获取依赖库列表
echo "分析依赖库..."
DEPS=$(ldd "$BUILD_DIR/$APP_NAME" | grep "=>" | awk '{print $3}' | grep -v "not found" | sort | uniq)

# 复制依赖库
echo "复制依赖库..."
for lib in $DEPS; do
    if [ -f "$lib" ]; then
        echo "复制: $lib"
        cp "$lib" "$PACKAGE_DIR/opt/netmanager/lib/"
    fi
done

# 修改可执行文件的RPATH，使其使用相对路径
echo "修改可执行文件的库路径..."
if command -v patchelf >/dev/null 2>&1; then
    patchelf --set-rpath '$ORIGIN/lib' "$PACKAGE_DIR/opt/netmanager/$APP_NAME"
    echo "使用patchelf设置RPATH成功"
else
    echo "警告: patchelf未安装，将使用启动脚本设置库路径"
fi

# 复制资源文件
echo "复制资源文件..."
if [ -d "$BUILD_DIR/resources" ]; then
    cp -r "$BUILD_DIR/resources"/* "$PACKAGE_DIR/opt/netmanager/resources/"
else
    echo "警告: resources目录不存在"
fi

# 创建启动脚本
echo "创建启动脚本..."
cat > "$PACKAGE_DIR/opt/netmanager/run.sh" << 'EOF'
#!/bin/bash

# 网络管理器GUI启动脚本
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 设置库路径（如果patchelf未使用）
export LD_LIBRARY_PATH="$SCRIPT_DIR/lib:$LD_LIBRARY_PATH"

# 设置Qt插件路径
export QT_PLUGIN_PATH="$SCRIPT_DIR/lib/qt5/plugins"

# 设置Qt平台主题
#export QT_QPA_PLATFORMTHEME=gtk3

# 启动程序
exec "$SCRIPT_DIR/network_manager_gui" "$@"
EOF

chmod +x "$PACKAGE_DIR/opt/netmanager/run.sh"

# 创建桌面快捷方式
echo "创建桌面快捷方式..."
cat > "$PACKAGE_DIR/usr/share/applications/network-manager-gui.desktop" << 'EOF'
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
ln -sf "/opt/netmanager/run.sh" "$PACKAGE_DIR/usr/local/bin/network-manager-gui"

# 创建DEB控制文件
echo "创建DEB控制文件..."
cat > "$PACKAGE_DIR/DEBIAN/control" << EOF
Package: $PACKAGE_NAME
Version: $VERSION-$RELEASE
Architecture: $ARCH
Maintainer: BTWISE <support@btwise.com>
Depends: libc6 (>= 2.17), libstdc++6 (>= 4.8.1), libgcc1 (>= 1:4.8.1), libqt5core5a (>= 5.15.0), libqt5widgets5 (>= 5.15.0), libqt5network5 (>= 5.15.0), libqt5gui5 (>= 5.15.0), libpolkit-qt5-1-1 (>= 0.200.0)
Recommends: qt5-gtk-platformtheme
Section: net
Priority: optional
Homepage: https://github.com/btwise/network-manager-gui
Description: Linux网络连接管理器GUI
 Linux网络连接管理器GUI是一个基于Qt5的图形界面工具，用于管理Linux系统的网络连接。
 支持以太网、WiFi、VPN等多种网络连接类型的管理和配置。
 .
 主要功能：
  * 网络连接状态监控
  * 网络配置管理
  * 网络诊断工具
  * 图形化配置界面
  * 支持多种网络类型
EOF

# 创建安装后脚本
echo "创建安装后脚本..."
cat > "$PACKAGE_DIR/DEBIAN/postinst" << 'EOF'
#!/bin/bash
set -e

# 更新桌面数据库
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/share/applications
fi

# 更新图标缓存
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
fi

echo "网络管理器GUI安装完成！"
echo "可以通过以下方式启动程序："
echo "1. 桌面快捷方式"
echo "2. 命令行: network-manager-gui"
echo "3. 直接运行: /opt/netmanager/run.sh"
EOF

chmod +x "$PACKAGE_DIR/DEBIAN/postinst"

# 创建卸载前脚本
echo "创建卸载前脚本..."
cat > "$PACKAGE_DIR/DEBIAN/prerm" << 'EOF'
#!/bin/bash
set -e

echo "正在卸载网络管理器GUI..."
EOF

chmod +x "$PACKAGE_DIR/DEBIAN/prerm"

# 创建卸载后脚本
echo "创建卸载后脚本..."
cat > "$PACKAGE_DIR/DEBIAN/postrm" << 'EOF'
#!/bin/bash
set -e

# 更新桌面数据库
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database /usr/share/applications
fi

# 更新图标缓存
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t /usr/share/icons/hicolor 2>/dev/null || true
fi

if [ "$1" = "purge" ]; then
    echo "网络管理器GUI完全卸载完成！"
fi
EOF

chmod +x "$PACKAGE_DIR/DEBIAN/postrm"

# 创建版权文件
echo "创建版权文件..."
cat > "$PACKAGE_DIR/DEBIAN/copyright" << 'EOF'
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: network-manager-gui
Source: https://github.com/btwise/network-manager-gui

Files: *
Copyright: 2024 BTWISE
License: GPL-3.0+
 This program is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.
 .
 This program is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.
 .
 You should have received a copy of the GNU General Public License
 along with this program.  If not, see <https://www.gnu.org/licenses/>.
EOF

# 计算包大小
echo "计算包大小..."
PACKAGE_SIZE=$(du -sk "$PACKAGE_DIR" | awk '{print $1}')

# 更新控制文件中的包大小
sed -i "s/^Installed-Size:.*/Installed-Size: $PACKAGE_SIZE/" "$PACKAGE_DIR/DEBIAN/control"

# 构建DEB包
echo "构建DEB包..."
cd "$DEB_BUILD_DIR"
dpkg-deb --build "$(basename "$PACKAGE_DIR")"

# 复制生成的DEB包到项目目录
DEB_FILE="${PACKAGE_NAME}_${VERSION}-${RELEASE}_${ARCH}.deb"
if [ -f "$DEB_FILE" ]; then
    cp "$DEB_FILE" "$SCRIPT_DIR/"
    echo "DEB包已创建: $SCRIPT_DIR/$DEB_FILE"
    
    # 显示包信息
    echo ""
    echo "=== 包信息 ==="
    dpkg-deb -I "$SCRIPT_DIR/$DEB_FILE"
    echo ""
    echo "=== 包内容 ==="
    dpkg-deb -c "$SCRIPT_DIR/$DEB_FILE" | head -20
    echo "..."
else
    echo "错误: 未找到生成的DEB文件"
    exit 1
fi

# 清理构建目录
echo "清理构建目录..."
rm -rf "$DEB_BUILD_DIR"

echo ""
echo "DEB包构建完成！"
echo "安装方法: sudo dpkg -i $DEB_FILE"
echo "修复依赖: sudo apt-get install -f"
echo "卸载方法: sudo dpkg -r $PACKAGE_NAME"
echo "完全卸载: sudo dpkg --purge $PACKAGE_NAME" 