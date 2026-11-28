set(game TempleOfMadness)

file(GLOB_RECURSE game_sources CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/src/*.cpp")

add_executable(${game} ${game_sources})
target_link_directories(${game} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")
target_link_libraries(${game} PRIVATE tome::options tome::tome tome::gameplay)
tome_set_warnings(${game})

if(WIN32 AND NOT TOME_DEV_TOOLS)
    set_target_properties(${game} PROPERTIES WIN32_EXECUTABLE ON)
endif ()

add_custom_target(${game}_resources
        COMMAND "${CMAKE_COMMAND}" -E copy_directory_if_different
                "${CMAKE_CURRENT_SOURCE_DIR}/resources" "$<TARGET_FILE_DIR:${game}>/resources"
        COMMENT "Copying ${game} resources"
)

if(WIN32)
    add_custom_command(TARGET ${game} POST_BUILD
            COMMAND "${CMAKE_COMMAND}" -E copy_if_different
            "$<TARGET_RUNTIME_DLLS:${game}>" "$<TARGET_FILE_DIR:${game}>"
            COMMAND_EXPAND_LISTS
            VERBATIM)
endif()

if(BUILD_TESTING)
    file(GLOB_RECURSE test_sources CONFIGURE_DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/test/*.cpp")
    if(test_sources)
        set(tested_sources ${game_sources})
        list(FILTER tested_sources EXCLUDE REGEX "/src/main\\.cpp$")

        add_executable(${game}_tests ${test_sources} ${tested_sources})
        target_include_directories(${game}_tests PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")
        target_link_libraries(${game}_tests PRIVATE
                tome::options tome::tome tome::gameplay doctest::doctest_with_main)
        tome_set_warnings(${game}_tests)
        tome_discover_tests(${game}_tests LABELS game ${game})
    endif()
endif ()