#!/usr/bin/env bash
set -euo pipefail

# Find built ISO image
ISO_PATH=$(find baklava/out -name "baklava-*.iso" | head -n 1)
if [[ -z "${ISO_PATH}" ]]; then
    echo "Error: No built ISO found in baklava/out/."
    echo "Please build the ISO first by running: cd baklava && make clean && make iso"
    exit 1
fi

# Ensure virtual disk exists
DISK_PATH="${HOME}/baklava.qcow2"
if [[ ! -f "${DISK_PATH}" ]]; then
    echo "Creating 20GB virtual disk at ${DISK_PATH}..."
    qemu-img create -f qcow2 "${DISK_PATH}" 20G
fi

# Prepare temp UEFI var store
TEMP_VARS="/tmp/OVMF_VARS_baklava.fd"
cp -f /usr/share/edk2/x64/OVMF_VARS.4m.fd "${TEMP_VARS}"

# Setup KVM flag
KVM_FLAG=""
CPU_FLAG="-cpu max"
if [[ -w /dev/kvm ]]; then
    KVM_FLAG="-enable-kvm"
    CPU_FLAG="-cpu host"
    echo "KVM acceleration enabled."
else
    echo "KVM not available; running with emulation (slower)."
fi

echo "Booting VM in QEMU with UEFI..."
echo "ISO: ${ISO_PATH}"
echo "Disk: ${DISK_PATH}"

exec qemu-system-x86_64 \
	${KVM_FLAG} \
	-machine type=q35,smm=on,usb=on \
	${CPU_FLAG} \
	-smp 4 \
	-m 3G \
	-vga virtio \
	-device virtio-scsi-pci,id=scsi0 \
	-device scsi-cd,bus=scsi0.0,drive=cdrom0 \
	-drive id=cdrom0,if=none,format=raw,media=cdrom,read-only=on,file="${ISO_PATH}" \
	-device scsi-hd,bus=scsi0.0,drive=hd0 \
	-drive id=hd0,if=none,format=qcow2,file="${DISK_PATH}" \
	-drive if=pflash,format=raw,unit=0,file=/usr/share/edk2/x64/OVMF_CODE.secboot.4m.fd,read-only=on \
	-drive if=pflash,format=raw,unit=1,file="${TEMP_VARS}" \
	-global driver=cfi.pflash01,property=secure,value=off \
	-device qemu-xhci -device usb-kbd -device usb-mouse -device usb-tablet \
	-netdev user,id=net0,hostfwd=tcp::60022-:22 \
	-device virtio-net-pci,romfile=,netdev=net0 \
	-serial stdio
