set(CMAKE_ASM_COMPILER ${RISCV-GCC})

# add definitions depending on the target
if (SDK_BUILD_TARGET STREQUAL "SAKURA-X")
	add_definitions(-D__SAKURA_X_TARGET__)
elseif (SDK_BUILD_TARGET STREQUAL "CW305")
	add_definitions(-D__CW305_TARGET__)
elseif (SDK_BUILD_TARGET STREQUAL "CW310")
	add_definitions(-D__CW310_TARGET__)
else()
	message(FATAL_ERROR "Unknown target: ${SDK_BUILD_TARGET}")
endif()

# source file list of RISC-V library
set(MINILIB_SRCS
	gpio.c
	iolib.c
	led.c
	printf.c
	rand.c
	scanf.c
	string.c
)

if(SDK_HARD_SERIAL)
	list(APPEND MINILIB_SRCS uartlite2.c)
else()
	list(APPEND MINILIB_SRCS pseudo_serial.c)
endif()

# merge both source lists
set(LIB_SRCS "")

foreach (SRC IN LISTS MINILIB_SRCS)
	list(APPEND LIB_SRCS "./${SRC}")
endforeach()


# create libminilib.a
add_library(minilib STATIC ${LIB_SRCS})
target_include_directories(minilib PRIVATE
							${CMAKE_CURRENT_SOURCE_DIR}/include
							${CMAKE_SOURCE_DIR}/include
							)

# compiler flags
set ( GCC_OPTS
	"-march=rv32im"
	"-mabi=ilp32"
	"-static"
	"-fno-builtin"
	"-g0"
	"-O2"
)
set (CLANG_OPTS
	"-target"
	"riscv32"
	"-march=rv32im"
	"-mabi=ilp32"
	"-static"
	"-fno-builtin"
	"-g0"
	"-O2"
)

if (SDK_DEFAULT_C_COMPILER STREQUAL "clang")
	target_compile_options(minilib PRIVATE ${CLANG_OPTS})
else()
	target_compile_options(minilib PRIVATE ${GCC_OPTS})
endif()

enable_language(ASM)
# start up routine
add_library(start OBJECT start.s)
target_compile_options(start PRIVATE ${GCC_OPTS})
# exception handler
add_library(ex_handler OBJECT ex_handler.s)
target_compile_options(ex_handler PRIVATE ${GCC_OPTS})

install(FILES $<TARGET_OBJECTS:start>
	DESTINATION lib
	RENAME start.o
)

install(FILES $<TARGET_OBJECTS:ex_handler>
	DESTINATION lib
	RENAME ex_handler.o
)

install(TARGETS minilib
	DESTINATION lib
)

