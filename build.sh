#!/bin/bash

prog=$(realpath "$0")
root=$(dirname "$prog")
rc=0

export INCLUDE_PATH=./go-bert.cpp
export LIBRARY_PATH=./go-bert.cpp

function print_usage {
    echo "Usage: ${prog} [options...]"
    echo
    echo "Available options:"
    echo "  -h      prints this help"
    echo "  -bert   build go-bert.cpp"
    echo "  -f      fetch models"
    echo "  -b      build service"
    echo "  -d      build docker image"
}

function do_echo {
    echo "[CMD] $@"
    TIMEFORMAT="[INFO] took %3lR"
    time "$@"
    code=$?
    if [ $code -ne 0 ]; then
        rc=$code
        echo "[ERROR] return code $rc"
    fi
}

function build_gobert {
    do_echo git submodule update --init --recursive

    if ! grep -q "temporary workaround" ./go-bert.cpp/gobert.cpp; then
        do_echo git -C go-bert.cpp apply ../go-bert.patch
    fi

    do_echo make -C ./go-bert.cpp libgobert.a
}

function fetch_models {
    do_echo mkdir -p models/7B
    if [ -f "models/7B/ggml-model-q4_0.bin" ]; then
        echo "[INFO] models/7B/ggml-model-q4_0.bin already exists; skipping"
    else
        do_echo wget -O models/7B/ggml-model-q4_0.bin https://huggingface.co/skeskinen/ggml/resolve/main/all-MiniLM-L6-v2/ggml-model-q4_0.bin
    fi
}

function build_service {
    do_echo mkdir -p bin
    do_echo go build -o bin/service .
}

function docker_build {
    do_echo git submodule update --init --recursive
    do_echo docker build . -t go-embed:latest

    echo "[INFO] Run with:"
    echo "[INFO] docker run -d --rm -p 9999:9999 go-embed:latest"
}

while [ "$#" -gt "0" ]; do
    arg=$1
    shift

    case $arg in
        -h)
            print_usage
            exit 0
            ;;
        -bert)
            build_gobert
            ;;
        -f)
            fetch_models
            ;;
        -b)
            if [ ! -f "./go-bert.cpp/libgobert.a" ]; then
                build_gobert
            fi
            build_service
            ;;
        -d)
            docker_build
            ;;
        *)
            echo "[ERROR] unrecognized argument '${arg}'"
            print_usage
            exit 1
            ;;
    esac 
done

exit $rc
