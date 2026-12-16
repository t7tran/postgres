FROM postgres:18.7-alpine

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
