add_subdirectory(core)

if(TOME_DEV_TOOLS)
    # add_subdirectory(devtools)
endif ()

tome_add_aggregate(tome ALIAS tome::tome LAYER engine)