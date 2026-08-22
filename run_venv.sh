#!/bin/bash

set -euo pipefail

# 프로젝트 디렉토리로 이동
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

VENV_DIR=".venv"
PYTHON_BIN="/opt/homebrew/bin/python3.13"

# 인자 확인
if [ $# -ne 1 ]; then
  echo "Usage: ./run_venv.sh <YouTube URL>" >&2
  exit 1
fi

YOUTUBE_URL="$1"

# Python 3.13 확인
if [ ! -x "$PYTHON_BIN" ]; then
  echo "Python 3.13을 찾을 수 없습니다: $PYTHON_BIN" >&2
  echo "brew install python@3.13 을 실행해주세요." >&2
  exit 1
fi

echo "사용할 Python:"
"$PYTHON_BIN" --version

# 기존 가상환경이 Python 3.9로 만들어졌을 수 있으므로 삭제
if [ -d "$VENV_DIR" ]; then
  echo "기존 가상환경 삭제..."
  rm -rf "$VENV_DIR"
fi

# Python 3.13으로 가상환경 생성
echo "가상환경 생성..."
"$PYTHON_BIN" -m venv "$VENV_DIR"

# 가상환경 활성화
source "$VENV_DIR/bin/activate"

echo "가상환경 Python:"
python --version

echo "Python 경로:"
which python

# pip 업데이트
python -m pip install --upgrade pip

# 의존성 설치
python -m pip install --upgrade -r requirements.txt

echo "yt-dlp 버전:"
python -m yt_dlp --version

echo "다운로드 시작..."

# Python 프로그램 실행
python yt_audio_down.py "$YOUTUBE_URL"

# 가상환경 종료
deactivate

echo "완료"
