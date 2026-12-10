#!/bin/sh
version="20.5-Nexus"
source_img_name="CoreELEC-Amlogic-ng.arm-${version}-Generic"
source_img_file="${source_img_name}.img.gz"
source_img_url="https://github.com/twfjcn/CM311-1a-CoreELEC/releases/download/cm311-1a/CoreELEC-Amlogic-ng.arm-20.5-Nexus-Generic.img.gz"
target_img_prefix="CoreELEC-Amlogic-ng.arm-${version}"
target_img_name="${target_img_prefix}-E900V22C-$(date +%Y.%m.%d)"
mount_point="target"
common_files="common-files"
system_root="SYSTEM-root"
kodi="kodi"
bin="bin"

etc_path="${system_root}/etc"
autostart_path="${system_root}/usr/bin"
modules_load_path="${system_root}/usr/lib/modules-load.d"
systemd_path="${system_root}/usr/lib/systemd/system"
libreelec_path="${system_root}/usr/lib/libreelec"
config_path="${system_root}/usr/config"
kodi_userdata="${mount_point}/.kodi/userdata"

echo "Welcome to build CoreELEC for Skyworth E900V22C!"
echo "Downloading CoreELEC-${version} generic image"
wget ${source_img_url} -O ${source_img_file} || exit 1
echo "Decompressing CoreELEC image"
gzip -d ${source_img_file} || exit 1

echo "Creating mount point"
mkdir ${mount_point}
echo "Mounting CoreELEC boot partition"
sudo mount -o loop,offset=4194304 ${source_img_name}.img ${mount_point}

echo "Copying E900V22C DTB file"
sudo cp ${common_files}/e900v22c.dtb ${mount_point}/dtb.img

echo "Decompressing SYSTEM image"
sudo unsquashfs -d ${system_root} ${mount_point}/SYSTEM

# 删除指定文件夹及内容
alist_addon_dir="${system_root}/usr/share/kodi/addons/script.cd2-alist.updates"
if [ -d "$alist_addon_dir" ]; then
    echo "删除 $alist_addon_dir 文件夹及内容"
    sudo rm -rf "$alist_addon_dir" || { echo "删除失败"; exit 1; }
    echo "成功删除 $alist_addon_dir"
else
    echo "$alist_addon_dir 文件夹不存在，跳过删除操作"
fi

echo "Copying modules-load conf for uwe5621ds"
sudo cp ${common_files}/wifi_dummy.conf ${modules_load_path}/wifi_dummy.conf
sudo chown root:root ${modules_load_path}/wifi_dummy.conf
sudo chmod 0664 ${modules_load_path}/wifi_dummy.conf

echo "Copying systemd service file for uwe5621ds"
sudo cp ${common_files}/sprd_sdio-firmware-aml.service ${systemd_path}/sprd_sdio-firmware-aml.service
sudo chown root:root ${systemd_path}/sprd_sdio-firmware-aml.service
sudo chmod 0664 ${systemd_path}/sprd_sdio-firmware-aml.service
sudo ln -s ../sprd_sdio-firmware-aml.service ${systemd_path}/multi-user.target.wants/sprd_sdio-firmware-aml.service

echo "Copying fs-resize script"
sudo cp ${common_files}/fs-resize ${libreelec_path}/fs-resize
sudo chown root:root ${libreelec_path}/fs-resize
sudo chmod 0775 ${libreelec_path}/fs-resize

echo "Copying autostart script"
sudo cp ${common_files}/autostart.sh ${autostart_path}/autostart.sh
sudo chmod 0775 ${autostart_path}/autostart.sh

echo "Copying os-release file"
sudo cp ${common_files}/os-release ${etc_path}/os-release
sudo chmod 0664 ${etc_path}/os-release

echo "Copying kodi file path"
sudo cp -r ${kodi} ${system_root}/usr/share

echo "Copying bin file path"
sudo cp -r ${bin} ${system_root}/usr/

# 赋予 /usr/bin/startgo, /usr/bin/bootgo 和 /usr/bin/chat 执行权限
sudo chmod +x ${system_root}/usr/bin/startgo
sudo chmod +x ${system_root}/usr/bin/bootgo
sudo chmod +x ${system_root}/usr/bin/chat

# 检查权限是否设置成功
if [ -x ${system_root}/usr/bin/startgo ] && [ -x ${system_root}/usr/bin/bootgo ] && [ -x ${system_root}/usr/bin/chat ]; then
    echo "/usr/bin/startgo, /usr/bin/bootgo 和 /usr/bin/chat 已成功赋予执行权限。"
else
    echo "赋予 /usr/bin/startgo, /usr/bin/bootgo 和 /usr/bin/chat 执行权限失败。"
    exit 1
fi

# 赋予 /usr/bin/ 下的 fin 和 /usr/bin/ 下的 vs 执行权限
sudo chmod +x ${system_root}/usr/bin/fin
sudo chmod +x ${system_root}/usr/bin/vs

# 检查权限是否设置成功
if [ -x ${system_root}/usr/bin/fin ] && [ -x ${system_root}/usr/bin/vs ]; then
    echo "/usr/bin/fin 和 /usr/bin/vs 已成功赋予执行权限。"
else
    echo "赋予 /usr/bin/fin 和 /usr/bin/vs 执行权限失败。"
    exit 1
fi

# 赋予 /usr/bin/setboot 文件执行权限
sudo chmod +x ${system_root}/usr/bin/setboot

# 检查权限是否设置成功
if [ -x ${system_root}/usr/bin/setboot ]; then
    echo "/usr/bin/setboot 已成功赋予执行权限。"
else
    echo "赋予 /usr/bin/setboot 执行权限失败。"
    exit 1
fi

# 赋予 /usr/bin/updatecheck 文件执行权限
sudo chmod +x ${system_root}/usr/bin/updatecheck

# 检查权限是否设置成功
if [ -x ${system_root}/usr/bin/updatecheck ]; then
    echo "/usr/bin/updatecheck 已成功赋予执行权限。"
else
    echo "赋予 /usr/bin/updatecheck 执行权限失败。"
    exit 1
fi

# 赋予 /usr/bin/cnima 和 /usr/bin/andriod 文件读取权限
sudo chmod +r ${system_root}/usr/bin/cnima
sudo chmod +r ${system_root}/usr/bin/andriod

# 检查权限是否设置成功
if [ -r ${system_root}/usr/bin/cnima ] && [ -r ${system_root}/usr/bin/andriod ]; then
    echo "/usr/bin/cnima 和 /usr/bin/andriod 已成功赋予读取权限。"
else
    echo "赋予 /usr/bin/cnima 和 /usr/bin/andriod 读取权限失败。"
    exit 1
fi

# 删除文件前检查文件是否存在
if [ -f ${system_root}/usr/share/kodi/.kodi.zip ]; then
    sudo rm ${system_root}/usr/share/kodi/.kodi.zip
    if [ $? -ne 0 ]; then
        echo "删除 /usr/share/kodi/.kodi.zip 文件失败"
        exit 1
    fi
fi

echo "Downloading.kodi.zip file"
wget -O.kodi.zip "https://ykj-eos-dg5-01.eos-dongguan-6.cmecloud.cn/c6b66fab2ccf48ec9870e8fe4a50d8fe086?response-content-disposition=attachment%3B%20filename%2A%3DUTF-8%27%27.kodi.zip&X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Date=20261210T035149Z&X-Amz-SignedHeaders=host&X-Amz-Expires=900&X-Amz-Credential=9T1UKBIX6OJSR5XN2F2T%2F20261210%2Fdefault%2Fs3%2Faws4_request&t=2&r=1955694419483097856.1955694419483097857&u=1039889218191379647&ot=personal&oi=1039889218191379647&f=Fhl6ilddRJlY1U-gqpdRBD5WGAv4Z0TVW&ext=eyJ1dCI6MSwidW0iOjAsImN0Ijo5LCJjaCI6IjEwMDAwMDM0In0%3D&X-Amz-Signature=6f5b2aabf133a467df2f3d970798f18d0dc60aeb78df2e0eb2d8a2a0807ce44f"
if [ $? -ne 0 ]; then
    echo "下载.kodi.zip 文件失败"
    exit 1
fi

# 移动文件前检查文件是否存在
if [ -f.kodi.zip ]; then
    sudo mv .kodi.zip ${system_root}/usr/share/kodi/
    if [ $? -ne 0 ]; then
        echo "移动.kodi.zip 文件失败"
        exit 1
    fi
else
    echo ".kodi.zip 文件未成功下载，无法移动"
    exit 1
fi

echo "Copying rc_keymap files"
sudo cp ${common_files}/rc_maps.cfg ${config_path}/rc_maps.cfg
sudo chown root:root ${config_path}/rc_maps.cfg
sudo chmod 0664 ${config_path}/rc_maps.cfg
sudo cp ${common_files}/e900v22c.rc_keymap ${config_path}/rc_keymaps/e900v22c
sudo chown root:root ${config_path}/rc_keymaps/e900v22c
sudo chmod 0664 ${config_path}/rc_keymaps/e900v22c
sudo cp ${common_files}/keymap.hwdb ${config_path}/hwdb.d/keymap.hwdb
sudo chown root:root ${config_path}/hwdb.d/keymap.hwdb
sudo chmod 0664 ${config_path}/hwdb.d/keymap.hwdb

echo "Copying autostart files"
sudo cp ${common_files}/autostart.sh ${config_path}/autostart.sh
sudo chown root:root ${config_path}/autostart.sh
sudo chmod 0755 ${config_path}/autostart.sh

echo "Compressing SYSTEM image"
sudo mksquashfs ${system_root} SYSTEM -comp lzo -Xalgorithm lzo1x_999 -Xcompression-level 9 -b 524288 -no-xattrs
echo "Replacing SYSTEM image"
sudo rm ${mount_point}/SYSTEM.md5
sudo dd if=/dev/zero of=${mount_point}/SYSTEM
sudo sync
sudo rm ${mount_point}/SYSTEM
sudo mv SYSTEM ${mount_point}/SYSTEM
sudo md5sum ${mount_point}/SYSTEM > SYSTEM.md5
sudo mv SYSTEM.md5 target/SYSTEM.md5
sudo rm -rf ${system_root}

echo "Unmounting CoreELEC boot partition"
sudo umount -d ${mount_point}
echo "Mounting CoreELEC data partition"
sudo mount -o loop,offset=541065216 ${source_img_name}.img ${mount_point}

echo "Creating keymaps directory for kodi"
sudo mkdir -p -m 0755 ${kodi_userdata}/keymaps
echo "Copying kodi config files"
sudo cp ${common_files}/advancedsettings.xml ${kodi_userdata}/advancedsettings.xml
sudo chown root:root ${kodi_userdata}/advancedsettings.xml
sudo chmod 0644 ${kodi_userdata}/advancedsettings.xml
sudo cp ${common_files}/backspace.xml ${kodi_userdata}/keymaps/backspace.xml
sudo chown root:root ${kodi_userdata}/keymaps/backspace.xml
sudo chmod 0644 ${kodi_userdata}/keymaps/backspace.xml

echo "Unmounting CoreELEC data partition"
sudo umount -d ${mount_point}
echo "Deleting mount point"
rm -rf ${mount_point}

echo "Rename image file"
mv ${source_img_name}.img ${target_img_name}.img
echo "Compressing CoreELEC image"
gzip ${target_img_name}.img
sha256sum ${target_img_name}.img.gz > ${target_img_name}.img.gz.sha256
