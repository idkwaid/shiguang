#!/usr/bin/env bash
# 拾光构建环境：工具链放在项目外（默认 ../android-toolchain），不依赖系统 JDK / Android SDK。
# 用法：source scripts/env.sh
set -a

SHIGUANG_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export SHIGUANG_ROOT

# 工具链目录：默认与项目同级（/home/jin/workspace/android-toolchain），可用 ANDROID_TOOLCHAIN_DIR 覆盖
TOOLCHAIN_ROOT="${ANDROID_TOOLCHAIN_DIR:-$(cd "${SHIGUANG_ROOT}/.." && pwd)/android-toolchain}"
export TOOLCHAIN_ROOT

# 固定版本，随 bootstrap-android.sh 安装
JDK_DIR="${TOOLCHAIN_ROOT}/jdk-21.0.13.1+2"
GRADLE_BIN="${TOOLCHAIN_ROOT}/gradle-9.6.0/bin"

export JAVA_HOME="${JAVA_HOME_OVERRIDE:-$JDK_DIR}"
export ANDROID_HOME="${ANDROID_HOME_OVERRIDE:-${TOOLCHAIN_ROOT}/sdk}"
export ANDROID_SDK_ROOT="${ANDROID_HOME}"
export GRADLE_USER_HOME="${GRADLE_USER_HOME_OVERRIDE:-${TOOLCHAIN_ROOT}/gradle-home}"
export PATH="${JAVA_HOME}/bin:${GRADLE_BIN}:${PATH}"

set +a
