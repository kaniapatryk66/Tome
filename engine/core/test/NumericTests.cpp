#include <tome/core/Numeric.hpp>

#include <doctest/doctest.h>

TEST_CASE("core: numeric aliases have the expected sizes")
{
    CHECK(sizeof(tome::i32) == 4);
    CHECK(sizeof(tome::i64) == 8);
    CHECK(sizeof(tome::f32) == 4);
}

#if TOME_DEV_TOOLS

TEST_CASE("core: dev tools definition reaches tests") { CHECK(true); }

#endif
