FROM postgres:18.7-alpine

# Security fixes in Alpine that the base image hasn't been rebuilt with yet:
# krb5-libs CVE-2026-155441 (critical), busybox CVE-2026-124747, CVE-2026-38753 and CVE-2026-38755.
# The build fails if it gets anything older. Drop this once the base image has them.
RUN apk upgrade --no-cache krb5-libs busybox busybox-binsh ssl_client && \
    for fixed in 'krb5-libs>=1.22.5-r0' 'busybox>=1.38.0-r13' 'busybox-binsh>=1.38.0-r13' 'ssl_client>=1.38.0-r13'; do \
        apk info -e "$fixed" || { echo "missing $fixed" >&2; exit 1; }; \
    done

COPY ./rootfs /

# Install support for pgvector extension.
# The clang/llvm version must match the one postgres was built with (used for JIT bitcode),
# so read it from pg_config instead of hard-coding it.
RUN LLVM_VERSION="$(pg_config --configure | sed -n 's|.*/usr/lib/llvm\([0-9]*\)/bin.*|\1|p')" && \
    test -n "$LLVM_VERSION" && \
    apk add --no-cache --virtual .build-deps git build-base "clang$LLVM_VERSION" "llvm$LLVM_VERSION-dev" && \
    cd /tmp && \
    git clone --branch v1.0.0 https://github.com/pgvector/pgvector.git && \
    cd pgvector && \
    make && \
    make install && \
    apk del .build-deps && \
    rm -rf /tmp/*

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["postgres"]
