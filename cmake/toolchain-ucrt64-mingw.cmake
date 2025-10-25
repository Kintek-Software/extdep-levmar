## CMake toolchain file equivalent to the Meson native file for Windows UCRT64 MinGW
## Use with: cmake -S . -B build -DCMAKE_TOOLCHAIN_FILE=cmake/toolchain-ucrt64-mingw.cmake

# Define paths and prefixes (adjust if your MSYS2 installation is in a different location)
set(MINGW_PREFIX "C:/msys64/ucrt64/bin/x86_64-w64-mingw32-")
set(MINGW_BIN "C:/msys64/ucrt64/bin")
set(CCACHE_BIN "${MINGW_BIN}/ccache.exe")

# Helper: prefer ccache wrapper if available
function(prefer_ccache varname exe)
  if(EXISTS "${CCACHE_BIN}")
    set(cmd "${CCACHE_BIN}")
    list(APPEND cmd "${exe}")
    set(${varname} "${cmd}" PARENT_SCOPE)
  else()
    set(${varname} "${exe}" PARENT_SCOPE)
  endif()
endfunction()

# Compilers
prefer_ccache(CMAKE_C_COMPILER_LIST "${MINGW_PREFIX}gcc.exe")
prefer_ccache(CMAKE_CXX_COMPILER_LIST "${MINGW_PREFIX}g++.exe")
prefer_ccache(CMAKE_Fortran_COMPILER_LIST "${MINGW_PREFIX}gfortran.exe")

# If ccache exists we set the actual compiler to the inner executable and use CMAKE_[LANG]_COMPILER_LAUNCHER
if(EXISTS "${CCACHE_BIN}")
  set(CMAKE_C_COMPILER "${MINGW_PREFIX}gcc.exe" CACHE PATH "C compiler")
  set(CMAKE_CXX_COMPILER "${MINGW_PREFIX}g++.exe" CACHE PATH "C++ compiler")
  set(CMAKE_Fortran_COMPILER "${MINGW_PREFIX}gfortran.exe" CACHE PATH "Fortran compiler")
  set(CMAKE_C_COMPILER_LAUNCHER "${CCACHE_BIN}")
  set(CMAKE_CXX_COMPILER_LAUNCHER "${CCACHE_BIN}")
  set(CMAKE_Fortran_COMPILER_LAUNCHER "${CCACHE_BIN}")
else()
  set(CMAKE_C_COMPILER "${MINGW_PREFIX}gcc.exe" CACHE PATH "C compiler")
  set(CMAKE_CXX_COMPILER "${MINGW_PREFIX}g++.exe" CACHE PATH "C++ compiler")
  set(CMAKE_Fortran_COMPILER "${MINGW_PREFIX}gfortran.exe" CACHE PATH "Fortran compiler")
endif()

# Tools
set(CMAKE_AR "${MINGW_BIN}/ar.exe")
set(CMAKE_RANLIB "${MINGW_BIN}/ranlib.exe")
set(CMAKE_STRIP "${MINGW_BIN}/strip.exe")
set(PKG_CONFIG_EXECUTABLE "${MINGW_BIN}/pkg-config.exe")
set(WINDRES_EXECUTABLE "${MINGW_BIN}/windres.exe")

# Compiler flags mapping from Meson
set(DEFAULT_C_FLAGS "-O2 -ffile-prefix-map=.=. -D_UCRT")
set(DEFAULT_CXX_FLAGS "-O2 -ffile-prefix-map=.=. -D_UCRT")

# Linker flags
set(DEFAULT_EXE_LINKER_FLAGS "-Wl,--no-insert-timestamp")
set(DEFAULT_SHARED_LINKER_FLAGS "-Wl,--no-insert-timestamp")

# Enable LTO by default
include(CheckIPOSupported)
check_ipo_supported(RESULT ipo_supported OUTPUT ipo_output)
if(ipo_supported)
  set(CMAKE_INTERPROCEDURAL_OPTIMIZATION TRUE)
else()
  # If IPO not supported, fall back to setting -flto on the flags
  list(APPEND DEFAULT_C_FLAGS "-flto")
  list(APPEND DEFAULT_CXX_FLAGS "-flto")
endif()

# Apply flags globally
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} ${DEFAULT_C_FLAGS}")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} ${DEFAULT_CXX_FLAGS}")
set(CMAKE_EXE_LINKER_FLAGS "${CMAKE_EXE_LINKER_FLAGS} ${DEFAULT_EXE_LINKER_FLAGS}")
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} ${DEFAULT_SHARED_LINKER_FLAGS}")

# Disable MSVC runtimes selection (equivalent to b_vscrt = 'none') - no-op for GCC toolchain
# Disable precompiled headers by default (b_pch = false)
set(CMAKE_POLICY_DEFAULT_CMP0072 NEW) # allow <target>.COMPILE_OPTIONS for generator expressions (best-effort)

# Export variables for user reference
set(TOOLCHAIN_MINGW_PREFIX "${MINGW_PREFIX}" CACHE STRING "MinGW prefix used by toolchain file")
set(TOOLCHAIN_MINGW_BIN "${MINGW_BIN}" CACHE PATH "MinGW bin dir used by toolchain file")

# Print summary at configure time
message(STATUS "Using UCRT64 MinGW toolchain: ${MINGW_BIN}")
message(STATUS "C compiler set to: ${CMAKE_C_COMPILER}")
message(STATUS "C++ compiler set to: ${CMAKE_CXX_COMPILER}")
