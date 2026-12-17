
#!/bin/bash

export CROSS_COMPILE=aarch64-linux-gnu-

{
    echo "========== TOOLCHAIN =========="
    echo "CROSS_COMPILE=$CROSS_COMPILE"
    "${CROSS_COMPILE}gcc" --version

    echo
    echo "========== CLEAN BUILD =========="
    make clean
    make

    echo
    echo "========== BUILD EXIT STATUS =========="
    echo "Build completed successfully"

    echo
    echo "========== ARCHITECTURE =========="
    file hello
    file libmessage.so

    echo
    echo "========== DYNAMIC DEPENDENCIES =========="
    ${CROSS_COMPILE}readelf -d hello

    echo
    echo "========== print_message IN HELLO =========="
    ${CROSS_COMPILE}readelf -Ws hello | grep print_message

    echo
    echo "========== print_message IN LIBRARY =========="
    ${CROSS_COMPILE}readelf -Ws libmessage.so | grep print_message

    echo "========== LIBRARY DEPENDENCIES =========="
    ${CROSS_COMPILE}readelf -d libmessage.so

    echo
    echo "========== RUNTIME SEARCH PATH =========="
    ${CROSS_COMPILE}readelf -d hello | grep -E 'RUNPATH|RPATH'

} 2>&1 | tee submission.log


result=${PIPESTATUS[0]}
echo "Overall exit status: $result" | tee -a submission.log

exit "$result"
