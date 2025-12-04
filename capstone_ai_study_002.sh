#!/bin/bash

# 캡스톤치맥회동 AI 스터디 shell script

# 스터디 개요
# 1. 파이썬 프로젝트의 환경 준비
# 2. 파이썬 코드 실행
# 3. 가상 환경 종료

# 스터디로 얻어갈 수 있는 능력
# * 단 하나의 명령으로 새로운 프로젝트의 환경 설정과 실행 준비를 끝내는 CI/CD의 기초 단계를 구현할 수 있습니다.
# * function을 활용해 모듈화된 스크립트를 만들 수 있습니다.
# * || exit 1 구문을 활용하여 중간 단계 에러 발생 시 전체 파이프라인을 깔끔하게 종료하고 정리하는 방법을 습득할 수 있습니다.

# [TODO]에 코드를 추가하면 됩니다!



# --- 전역 변수 설정 ---
VENV_NAME=".venv"
PYTHON_SCRIPT="test.py"

# 사용할 파이썬 찾기
function find_python {
    if command -v python3 >/dev/null 2>&1; then
        echo "python3"
    elif command -v python >/dev/null 2>&1; then
        echo "python"
    elif command -v py >/dev/null 2>&1; then
        echo "py"
    else
        return 1
    fi
}



# --- 함수 정의 영역 ---
# [TODO 1]. 가상 환경을 생성합니다.
function make_venv {
    echo "--- 가상 환경 확인 및 생성 ---"
    # 가상 환경 폴더가 없으면 새로 만듭니다.
    # 실패 시 1을 반환합니다.
    if [ -d "$VENV_NAME" ]; then
        echo "기존 가상 환경이 있습니다: $VENV_NAME"
        return 0
    fi

    PY_CMD=$(find_python) || {
        echo "[ERROR] python 실행 파일을 찾을 수 없습니다."
        return 1
    }

    echo "사용할 파이썬: $PY_CMD"

    "$PY_CMD" -m venv "$VENV_NAME" || {
        echo "[ERROR] 가상 환경 생성 실패"
        return 1
    }

    echo "가상 환경 생성 완료: $VENV_NAME"
    return 0
}



# [TODO 2]. 가상 환경을 활성화합니다.
function activate_venv {
    echo "--- 가상 환경 활성화 ---"
    # 실패 시 1을 반환합니다.
    if [ ! -d "$VENV_NAME" ]; then
        echo "[ERROR] 가상 환경이 존재하지 않습니다: $VENV_NAME"
        return 1
    fi

    # Windows (Scripts) / Linux,Mac (bin) 둘 다 처리
    if [ -f "$VENV_NAME/Scripts/activate" ]; then
        # shellcheck source=/dev/null
        source "$VENV_NAME/Scripts/activate" || {
            echo "[ERROR] 가상 환경 활성화 실패 (Windows)"
            return 1
        }
    elif [ -f "$VENV_NAME/bin/activate" ]; then
        # shellcheck source=/dev/null
        source "$VENV_NAME/bin/activate" || {
            echo "[ERROR] 가상 환경 활성화 실패 (Linux/Mac)"
            return 1
        }
    else
        echo "[ERROR] activate 스크립트를 찾을 수 없습니다."
        return 1
    fi

    return 0
}


# [TODO 3]. transformers 라이브러리를 설치합니다.
function install_deps {
    echo "--- 라이브러리 설치 ---"
    # 실패 시 1을 반환합니다.
    pip install transformers || {
        echo "[ERROR] transformers 설치 실패"
        return 1
    }
    pip install torch --index-url https://download.pytorch.org/whl/cpu || {
        echo "[ERROR] torch 설치 실패"
        return 1
    }

    return 0
}


# [TODO 4]. Python 코드를 실행합니다.
function run_code {
    echo "--- Python 코드 실행 ---"
    # 실패 시 1을 반환합니다.
    if [ ! -f "$PYTHON_SCRIPT" ]; then
        echo "[ERROR] Python 스크립트를 찾을 수 없습니다: $PYTHON_SCRIPT"
        return 1
    fi

    python "$PYTHON_SCRIPT" || {
        echo "[ERROR] Python 코드 실행 실패"
        return 1
    }
    return 0
}


# [TODO 5]. 가상 환경을 종료합니다.
function deactivate_venv {
    echo "---가상 환경 종료 ---"
    # 실패 시 1을 반환합니다.
    echo "--- 가상 환경 종료 ---"
    # deactivate 함수가 정의돼 있을 때만 호출
    if type deactivate >/dev/null 2>&1; then
        deactivate
    fi
    return 0
}


# --- 실행 흐름 ---
# 실패 시 '|| exit 1' 구문을 사용하여 프로그램을 종료합니다.

# 1. 가상 환경 생성
make_venv || exit 1

# 2. 가상 환경 활성화
activate_venv || { deactivate_venv; exit 1; }

# 3. 라이브러리 설치
install_deps || { deactivate_venv; exit 1; }

# 4. 파이썬 코드 실행
run_code || { deactivate_venv; exit 1; }

# 5. 가상 환경 종료
deactivate_venv

echo "=== 모든 작업 완료 ==="
EOF
