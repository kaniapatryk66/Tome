include_guard(GLOBAL)

set(TOME_WARNINGS_GCC_CLANG
        -Wall
        -Wextra
        -Wpedantic
        -Wconversion
        -Wsign-conversion
        -Wshadow
        -Wnon-virtual-dtor
        -Wold-style-cast
        -Wimplicit-fallthrough
        -Wundef
)

set(TOME_WARNINGS_MSVC
        /W4
        /permissive-
        /utf-8
)

function(tome_set_warnings target)
    get_target_property(type ${target} TYPE)
    if(type STREQUAL "INTERFACE_LIBRARY")
        return()
    endif()

    target_compile_options(${target} PRIVATE
            "$<IF:$<CXX_COMPILER_FRONTEND_VARIANT:MSVC>,${TOME_WARNINGS_MSVC},${TOME_WARNINGS_GCC_CLANG}>"
    )

    set_target_properties(${target} PROPERTIES COMPILE_WARNING_AS_ERROR ${TOME_WARNINGS_AS_ERRORS})
endfunction()