# 1. Select toolchain
export CROSS_COMPILE=aarch64-linux-

# 2. Check toolchain
${CROSS_COMPILE}gcc --version

# 3. Clean build
make clean

# 4. Build application and shared library
make

# 5. Verify executable architecture
file hello

# 6. Verify shared library architecture
file libmessage.so

# 7. Inspect executable dependencies and RUNPATH
${CROSS_COMPILE}readelf -d hello

# 8. Inspect executable symbol
${CROSS_COMPILE}readelf -Ws hello | grep print_message

# 9. Inspect shared library symbol
${CROSS_COMPILE}readelf -Ws libmessage.so | grep print_message

# 10. Inspect shared library dependencies
${CROSS_COMPILE}readelf -d libmessage.so

# 11. Inspect puts symbol
${CROSS_COMPILE}readelf -Ws libmessage.so | grep puts

# 12. Verify RUNPATH and NEEDED entries
${CROSS_COMPILE}readelf -d hello | grep -E 'NEEDED|RUNPATH|RPATH'

