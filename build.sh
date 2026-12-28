#!/bin/bash
#Script to build buildroot configuration
#Author: Siddhant Jajoo
#Modified by zhu30844


set -e 
cd `dirname $0`

source shared.sh

EXTERNAL_REL_BUILDROOT=../base_external
BR2_DL_DIR=../dl
DEBUG_CONFIG=base_external/configs/linux-debug.config
KERNEL_CONFIG=board/qemu/aarch64-virt/linux.config
git submodule init
git submodule sync
git submodule update




if [ -f "$DEBUG_CONFIG" ]; then
    echo "Using debug kernel configuration"
    cmp -s "$DEBUG_CONFIG" "buildroot/$KERNEL_CONFIG" ||
        cp "$DEBUG_CONFIG" "buildroot/$KERNEL_CONFIG"
else
    echo "Using default kernel configuration"
    git -C buildroot restore -- "$KERNEL_CONFIG"
fi


if [ ! -e buildroot/.config ]
then
	echo "MISSING BUILDROOT CONFIGURATION FILE"

	if [ -e ${AESD_MODIFIED_DEFCONFIG} ]
	then
		echo "USING ${AESD_MODIFIED_DEFCONFIG}"
		make -C buildroot defconfig BR2_EXTERNAL=${EXTERNAL_REL_BUILDROOT} BR2_DEFCONFIG=${AESD_MODIFIED_DEFCONFIG_REL_BUILDROOT}
	else
		echo "Run ./save_config.sh to save this as the default configuration in ${AESD_MODIFIED_DEFCONFIG}"
		echo "Then add packages as needed to complete the installation, re-running ./save_config.sh as needed"
		make -C buildroot defconfig BR2_EXTERNAL=${EXTERNAL_REL_BUILDROOT} BR2_DEFCONFIG=${AESD_DEFAULT_DEFCONFIG}
	fi
else
	echo "USING EXISTING BUILDROOT CONFIG"
	echo "To force update, delete .config or make changes using make menuconfig and build again."
	make -C buildroot BR2_EXTERNAL=${EXTERNAL_REL_BUILDROOT} BR2_DL_DIR=${BR2_DL_DIR}

fi
