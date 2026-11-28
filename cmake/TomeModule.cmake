include_guard(GLOBAL)

add_library(tome_options INTERFACE)
add_library(tome::options ALIAS tome_options)

target_compile_features(tome_options INTERFACE cxx_std_23)

target_compile_definitions(tome_options INTERFACE
        TOME_DEV_TOOLS=$<BOOL:${TOME_DEV_TOOLS}>
        TOME_PROFILING=$<BOOL:${TOME_PROFILING}>
)

if(TOME_SANITIZER)
    if (CMAKE_CXX_COMPILER_FRONTEND_VARIANT STREQUAL "MSVC")
        message(FATAL_ERROR "TOME_SANITIZER is supported on GCC and Clang only")
    endif ()
    target_compile_options(tome_options INTERFACE
            -fsanitize=${TOME_SANITIZER} -fno-omit-frame-pointer -fno-sanitize-recover=all)
    target_link_options(tome_options INTERFACE -fsanitize=${TOME_SANITIZER})
endif()

if(TOME_ODR_CHECK)
    if(NOT CMAKE_CXX_COMPILER_ID STREQUAL "GNU")
        message(FATAL_ERROR "TOME_ODR_CHECK needs GCC (LTO -Wodr)")
    endif()
    if(NOT CMAKE_INTERPROCEDURAL_OPTIMIZATION)
        message(FATAL_ERROR "TOME_ODR_CHECK needs CMAKE_INTERPROCEDURAL_OPTIMIZATION=ON")
    endif()
    target_link_options(tome_options INTERFACE -Wodr -Werror=odr)
endif()

function(tome_discover_tests test_target)
    cmake_parse_arguments(PARSE_ARGV 1 ARG "" "" "LABELS")

    doctest_discover_tests(${test_target} TEST_LIST ${test_target}_TESTS)

    set(script "${CMAKE_CURRENT_BINARY_DIR}/${test_target}_labels.cmake")
    file(WRITE "${script}"
            "if(${test_target}_TESTS)\n"
            "    set_tests_properties(\${${test_target}_TESTS} PROPERTIES LABELS \"${ARG_LABELS}\")\n"
            "endif()\n")
    set_property(DIRECTORY APPEND PROPERTY TEST_INCLUDE_FILES "${script}")
endfunction()

function(tome_add_tests target)
    cmake_parse_arguments(PARSE_ARGV 1 ARG "" "" "LABELS;DEPS")
    if(ARG_UNPARSED_ARGUMENTS)
        message(FATAL_ERROR "tome_add_tests(${target}): unknown arguments: ${ARG_UNPARSED_ARGUMENTS}")
    endif()

    file(GLOB_RECURSE sources CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/test/*.cpp")
    if(NOT sources)
        return()
    endif()

    set(test_target ${target}_tests)
    add_executable(${test_target} ${sources})
    target_include_directories(${test_target} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")
    target_link_libraries(${test_target} PRIVATE
            ${target} ${ARG_DEPS} tome::options doctest::doctest_with_main)
    tome_set_warnings(${test_target})

    tome_discover_tests(${test_target} LABELS ${ARG_LABELS})
endfunction()

function(tome_add_module name)
    cmake_parse_arguments(PARSE_ARGV 1 ARG "TEST_ONLY" "LAYER" "DEPS;PRIVATE_DEPS")
    if(ARG_UNPARSED_ARGUMENTS)
        message(FATAL_ERROR "tome_add_module(${name}): unknown arguments: ${ARG_UNPARSED_ARGUMENTS}")
    endif()
    if(NOT ARG_LAYER)
        set(ARG_LAYER engine)
    endif()

    if(ARG_LAYER STREQUAL "engine")
        set(target tome_${name})
        set(alias tome::${name})
        # Layering (§2): the engine never depends on the framework.
        foreach(dep IN LISTS ARG_DEPS ARG_PRIVATE_DEPS)
            if(dep MATCHES "^tome::gameplay::")
                message(FATAL_ERROR "tome_add_module(${name}): engine module depends on framework module ${dep}")
            endif()
        endforeach()
    elseif(ARG_LAYER STREQUAL "gameplay")
        set(target tome_gameplay_${name})
        set(alias tome::gameplay::${name})
    else()
        message(FATAL_ERROR "tome_add_module(${name}): LAYER must be engine or gameplay, got '${ARG_LAYER}'")
    endif()

    set(include_dir "${CMAKE_CURRENT_SOURCE_DIR}/include")
    set(source_dir  "${CMAKE_CURRENT_SOURCE_DIR}/src")
    file(GLOB_RECURSE sources CONFIGURE_DEPENDS "${source_dir}/*.cpp")

    if(sources)
        add_library(${target} STATIC ${sources})
        target_include_directories(${target}
                PUBLIC  "${include_dir}"
                PRIVATE "${source_dir}")
        target_link_libraries(${target}
                PUBLIC  tome::options ${ARG_DEPS}
                PRIVATE ${ARG_PRIVATE_DEPS})
        tome_set_warnings(${target})
    else()
        if(ARG_PRIVATE_DEPS)
            message(FATAL_ERROR "tome_add_module(${name}): header-only module cannot have PRIVATE_DEPS")
        endif()
        add_library(${target} INTERFACE)
        target_include_directories(${target} INTERFACE "${include_dir}")
        target_link_libraries(${target} INTERFACE tome::options ${ARG_DEPS})
    endif()
    add_library(${alias} ALIAS ${target})

    if(NOT ARG_TEST_ONLY)
        set_property(GLOBAL APPEND PROPERTY TOME_MODULES_${ARG_LAYER} ${alias})
    endif()

    if(BUILD_TESTING AND IS_DIRECTORY "${CMAKE_CURRENT_SOURCE_DIR}/test")
        tome_add_tests(${target} LABELS ${ARG_LAYER} ${name})
    endif()
endfunction()

function(tome_add_aggregate target)
    cmake_parse_arguments(PARSE_ARGV 1 ARG "" "ALIAS;LAYER" "")
    if(ARG_UNPARSED_ARGUMENTS OR NOT ARG_ALIAS OR NOT ARG_LAYER)
        message(FATAL_ERROR "usage: tome_add_aggregate(<target> ALIAS <alias> LAYER engine|gameplay)")
    endif()

    get_property(modules GLOBAL PROPERTY TOME_MODULES_${ARG_LAYER})
    add_library(${target} INTERFACE)
    target_link_libraries(${target} INTERFACE tome::options ${modules})
    add_library(${ARG_ALIAS} ALIAS ${target})
endfunction()