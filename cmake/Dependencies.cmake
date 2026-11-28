include_guard(GLOBAL)
include(FetchContent)

set(FETCHCONTENT_TRY_FIND_PACKAGE_MODE NEVER)
set(CMAKE_POLICY_DEFAULT_CMP0077 NEW)

set(SDL_SHARED       ON)
set(SDL_STATIC       OFF)
set(SDL_TEST_LIBRARY OFF)
set(SDL_TESTS        OFF)
set(SDL_EXAMPLES     OFF)

set(SDLIMAGE_VENDORED   OFF)
set(SDLIMAGE_BACKEND_STB ON)    # built-in PNG decoder, no libpng
set(SDLIMAGE_PNG_LIBPNG OFF)
set(SDLIMAGE_AVIF       OFF)
set(SDLIMAGE_JXL        OFF)
set(SDLIMAGE_TIF        OFF)
set(SDLIMAGE_WEBP       OFF)
set(SDLIMAGE_SAMPLES    OFF)
set(SDLIMAGE_TESTS      OFF)
set(SDLIMAGE_INSTALL    OFF)

FetchContent_Declare(SDL3       # release-3.4.20
        URL      https://github.com/libsdl-org/SDL/archive/f00dc919ca35b9756316e86c4777392de442f9b2.tar.gz
        URL_HASH SHA256=e6a9c4e75de8fe719f922dddc208627f77754a502909f457a1355981f20c21e0
        SYSTEM EXCLUDE_FROM_ALL)

FetchContent_Declare(SDL3_image # release-3.4.8
        URL      https://github.com/libsdl-org/SDL_image/archive/0891fc30428b518e7d018677bd6fa95c1a50f4c6.tar.gz
        URL_HASH SHA256=191bb94023a79b99b07ed7a43ed213ee38233503e2a860000a83fb7a2a041bf8
        SYSTEM EXCLUDE_FROM_ALL)

set(BUILD_SHARED_LIBS ON)
FetchContent_MakeAvailable(SDL3 SDL3_image)
set(BUILD_SHARED_LIBS OFF)

FetchContent_Declare(EnTT       # v4.0.0
        URL      https://github.com/skypjack/entt/archive/85c6bba014049b5de8fad49d25424df2f1f6a8c1.tar.gz
        URL_HASH SHA256=1160aaa50e9f28dc0e250079d6bc507e1566a9ee6db5f4f968a29d357ef17a00
        SYSTEM EXCLUDE_FROM_ALL)

FetchContent_Declare(tomlplusplus  # v3.5.1
        URL      https://github.com/marzer/tomlplusplus/archive/efd80e03356af65c7d4e61c56ffb326b34f8d0f4.tar.gz
        URL_HASH SHA256=036275301932ec0991885c59d38e8850a119a219b9dc543101432bbcc1f21207
        SYSTEM EXCLUDE_FROM_ALL)

set(JSON_BuildTests OFF)
set(JSON_Install    OFF)
FetchContent_Declare(nlohmann_json # v3.12.0
        URL      https://github.com/nlohmann/json/archive/55f93686c01528224f448c19128836e7df245f72.tar.gz
        URL_HASH SHA256=67f4cdd9ca930c9c1e130af4a437c7fc98fab77a2846fc2d2a14b4943831f8ef
        SYSTEM EXCLUDE_FROM_ALL)

FetchContent_MakeAvailable(EnTT tomlplusplus nlohmann_json)


if(BUILD_TESTING)
    set(DOCTEST_WITH_TESTS OFF)
    set(DOCTEST_NO_INSTALL ON)
    FetchContent_Declare(doctest    # v2.5.3
            URL      https://github.com/doctest/doctest/archive/2d0a9359a60c51affe2a9bebb1be1dca47868151.tar.gz
            URL_HASH SHA256=e64542c4ea68e9f381ccf6eae924cfdd652567c87c142d76fe92644fb4608149
            SYSTEM EXCLUDE_FROM_ALL)
    FetchContent_MakeAvailable(doctest)
    include("${doctest_SOURCE_DIR}/scripts/cmake/doctest.cmake")   # doctest_discover_tests()
endif()