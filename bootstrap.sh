#!/bin/sh
# Сборка NLB на новой машине без Java и Maven (Linux, macOS).
#
#   ./bootstrap.sh                 — скачать JDK 21 и Maven (если их ещё нет) и собрать дистрибутив (build.sh)
#   ./bootstrap.sh mvn test        — то же окружение для любой команды (здесь — тесты)
#
# Eclipse Temurin и Maven 3.9.9 ставятся в .tools/ без прав администратора.
# Архивы проверяются по закреплённым контрольным суммам.
# Нужны curl (или wget), tar и sha256sum/shasum — они есть в любом Linux и macOS.
set -e

MAVEN_VERSION=3.9.9
MAVEN_SHA512=a555254d6b53d267965a3404ecb14e53c3827c09c3b94b5678835887ab404556bfaf78dcfe03ba76fa2508649dca8531c74bca4d5846513522404d48e8c4ac8b
MAVEN_URL=https://archive.apache.org/dist/maven/maven-3/$MAVEN_VERSION/binaries/apache-maven-$MAVEN_VERSION-bin.tar.gz

ROOT=$(cd "$(dirname "$0")" && pwd)
TOOLS=${NLB_BOOTSTRAP_TOOLS:-$ROOT/.tools}
read -r JDK_VERSION < "$ROOT/tools/temurin-version.txt"
JDK_BUILD=$(printf '%s' "$JDK_VERSION" | tr + _)
JDK_TAG=jdk-$(printf '%s' "$JDK_VERSION" | sed 's/+/%2B/')
JDK_HOME=$TOOLS/temurin-$JDK_BUILD

case "$(uname -s)" in
    Linux) OS=linux ;;
    Darwin) OS=mac ;;
    *) echo "bootstrap.sh: эта ОС не поддерживается ($(uname -s)); на Windows — bootstrap.bat" >&2; exit 1 ;;
esac
case "$(uname -m)" in
    x86_64|amd64) ARCH=x64 ;;
    aarch64|arm64) ARCH=aarch64 ;;
    *) echo "bootstrap.sh: этот процессор не поддерживается ($(uname -m))" >&2; exit 1 ;;
esac
case "$OS-$ARCH" in
    linux-x64) JDK_SHA256=bb8a93f9ae6e7a693b2b721e85dbeff26ae1a77447985a8d7afcdd9c7cf6222e ;;
    linux-aarch64) JDK_SHA256=8c72816a6b308842d5ed1f13e5826b69c567da4784f7238d7e800efa71fe54b1 ;;
    mac-x64) JDK_SHA256=1b5eff1741bb83d32e2e19aade71452bb42e40f047c01d3e178d438304c9a26d ;;
    mac-aarch64) JDK_SHA256=48067f2b7c958ed104a9d8a5749be7d25220b0a356b4d2d1bcfaab3e16ad0b14 ;;
esac
JDK_FILE=OpenJDK21U-jdk_${ARCH}_${OS}_hotspot_$JDK_BUILD.tar.gz
JDK_URL=https://github.com/adoptium/temurin21-binaries/releases/download/$JDK_TAG/$JDK_FILE

download() {  # адрес файл
    if command -v curl >/dev/null 2>&1; then
        curl -fL --retry 3 --progress-bar -o "$2" "$1"
    else
        wget -O "$2" "$1"
    fi
}

check() {  # файл ожидаемая-сумма алгоритм(256|512)
    if command -v sha${3}sum >/dev/null 2>&1; then
        actual=$(sha${3}sum "$1" | cut -d' ' -f1)
    else
        actual=$(shasum -a "$3" "$1" | cut -d' ' -f1)
    fi
    if [ "$actual" != "$2" ]; then
        echo "bootstrap.sh: контрольная сумма $1 не совпала (SHA-$3: ожидалась $2, получена $actual)" >&2
        rm -f "$1"
        exit 1
    fi
}

# архив -> каталог: содержимое единственной папки архива (у JDK для macOS — её Contents/Home)
unpack() {  # архив каталог
    tmp="$2.part"
    rm -rf "$tmp" && mkdir -p "$tmp"
    tar -xzf "$1" -C "$tmp"
    top=$(find "$tmp" -mindepth 1 -maxdepth 1 -type d | head -n 1)
    if [ -d "$top/Contents/Home" ]; then
        top="$top/Contents/Home"
    fi
    rm -rf "$2"
    mv "$top" "$2"
    rm -rf "$tmp"
}

mkdir -p "$TOOLS"
if [ ! -x "$JDK_HOME/bin/java" ]; then
    echo "Скачиваю Eclipse Temurin $JDK_BUILD ($OS $ARCH)..." >&2
    download "$JDK_URL" "$TOOLS/$JDK_FILE"
    check "$TOOLS/$JDK_FILE" "$JDK_SHA256" 256
    unpack "$TOOLS/$JDK_FILE" "$JDK_HOME"
    rm -f "$TOOLS/$JDK_FILE"
fi
if [ "${1:-}" = --jdk-only ]; then
    printf '%s\n' "$JDK_HOME"
    exit 0
fi
if [ ! -x "$TOOLS/maven/bin/mvn" ]; then
    echo "Скачиваю Maven $MAVEN_VERSION..."
    download "$MAVEN_URL" "$TOOLS/maven.tar.gz"
    check "$TOOLS/maven.tar.gz" "$MAVEN_SHA512" 512
    unpack "$TOOLS/maven.tar.gz" "$TOOLS/maven"
    rm -f "$TOOLS/maven.tar.gz"
fi

JAVA_HOME=$JDK_HOME
PATH=$JAVA_HOME/bin:$TOOLS/maven/bin:$PATH
export JAVA_HOME PATH
cd "$ROOT"
if [ $# -eq 0 ]; then
    set -- sh ./build.sh
fi
exec "$@"
