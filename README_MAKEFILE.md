# Makefile 使用说明

## 基本构建命令

### 编译程序
```bash
make                    # 编译程序
make clean             # 清理编译文件
make distclean         # 完全清理（包括Makefile）
```

### RPM包构建

#### 一键构建RPM包
```bash
make rpm               # 编译程序并构建RPM包
```

#### 分步构建RPM包
```bash
make network_manager_gui    # 先编译程序
make build-rpm             # 再构建RPM包
```

#### 完整构建流程
```bash
make all-rpm              # 清理后重新编译并构建RPM包
```

#### 清理RPM构建文件
```bash
make clean-rpm            # 清理RPM构建临时文件
```

## RPM构建目标详解

### 主要目标
- `rpm`: 主目标，编译程序并构建RPM包
- `all-rpm`: 完整构建流程（清理+编译+打包）

### 中间目标（按执行顺序）
1. `check-rpm-tools`: 检查RPM构建工具
2. `create-rpm-dirs`: 创建RPM构建目录结构
3. `copy-files`: 复制可执行文件和依赖库
4. `set-rpath`: 设置可执行文件的RPATH
5. `create-run-script`: 创建启动脚本
6. `create-desktop-file`: 创建桌面快捷方式
7. `create-cmd-symlink`: 创建命令行快捷方式
8. `copy-resources`: 复制资源文件
9. `generate-spec`: 生成RPM spec文件
10. `build-rpm`: 执行rpmbuild命令

### 清理目标
- `clean-rpm`: 清理RPM构建临时文件

## 构建配置

### 可修改的变量
在Makefile中可以修改以下变量来自定义RPM包：

```makefile
PACKAGE_NAME = network-manager-gui    # 包名
VERSION = 1.0.0                      # 版本号
RELEASE = 1                          # 发布号
ARCH = x86_64                        # 架构
RPM_BUILD_DIR = $(HOME)/rpmbuild     # RPM构建目录
```

### 安装路径
- 程序安装到: `/opt/netmanager/`
- 命令行快捷方式: `/usr/local/bin/network-manager-gui`
- 桌面快捷方式: `/usr/share/applications/network-manager-gui.desktop`

## 系统要求

### 必需工具
- `rpmbuild`: RPM包构建工具
- `patchelf`: 可执行文件修改工具（可选，用于设置RPATH）

### 安装依赖工具
```bash
# CentOS/RHEL/openEuler
sudo yum install -y rpm-build patchelf

# Ubuntu/Debian
sudo apt-get install rpm-build patchelf
```

## 输出文件

### RPM包位置
构建完成后，RPM包位于：
```
$(HOME)/rpmbuild/RPMS/x86_64/network-manager-gui-1.0.0-1.x86_64.rpm
```

### 构建目录结构
```
$(HOME)/rpmbuild/
├── BUILD/           # 构建目录
├── RPMS/            # 生成的RPM包
├── SOURCES/         # 源码目录
├── SPECS/           # spec文件目录
├── SRPMS/           # 源码RPM包
└── BUILDROOT/       # 构建根目录
```

## 使用示例

### 典型构建流程
```bash
# 1. 确保代码是最新的
git pull

# 2. 一键构建RPM包
make rpm

# 3. 查看生成的RPM包
ls -la ~/rpmbuild/RPMS/x86_64/

# 4. 测试安装RPM包
sudo rpm -ivh ~/rpmbuild/RPMS/x86_64/network-manager-gui-1.0.0-1.x86_64.rpm
```

### 开发调试
```bash
# 只编译程序
make

# 测试运行
./network_manager_gui

# 清理后重新构建
make clean && make rpm
```

## 故障排除

### 常见问题

1. **rpmbuild命令未找到**
   ```bash
   sudo yum install -y rpm-build
   ```

2. **patchelf命令未找到**
   ```bash
   sudo yum install -y patchelf
   ```
   注意：即使没有patchelf，程序也能正常工作，只是会使用启动脚本设置库路径。

3. **权限问题**
   ```bash
   # 确保有写入权限
   chmod 755 ~/rpmbuild
   ```

4. **依赖库问题**
   ```bash
   # 检查程序依赖
   ldd network_manager_gui
   ```

### 调试构建过程
```bash
# 查看详细构建信息
make rpm V=1

# 分步执行
make check-rpm-tools
make create-rpm-dirs
make copy-files
# ... 继续其他步骤
```

## 自定义配置

### 修改版本信息
编辑Makefile中的变量：
```makefile
VERSION = 1.0.1    # 修改版本号
RELEASE = 2        # 修改发布号
```

### 修改包名
```makefile
PACKAGE_NAME = my-network-manager    # 修改包名
```

### 修改安装路径
修改Makefile中的路径变量：
```makefile
# 修改安装目录
INSTALL_DIR = $(BUILDROOT_DIR)
# 在copy-files目标中修改路径
@mkdir -p $(INSTALL_DIR)/usr/local/netmanager
@cp $(TARGET) $(INSTALL_DIR)/usr/local/netmanager/
```

## 最佳实践

1. **版本管理**: 每次发布前更新VERSION和RELEASE
2. **测试安装**: 构建后测试RPM包的安装和卸载
3. **清理构建**: 定期清理构建临时文件
4. **备份spec**: 重要的spec文件应该版本控制
5. **文档更新**: 更新版本时同步更新文档 