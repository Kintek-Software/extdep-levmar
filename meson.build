project('levmar', 'c',
  version : '2.6',
  license: 'GPL-2.0',
  default_options : [
    'warning_level=1',
])

if host_machine.system() == 'darwin'
  lapack_dep = dependency('appleframeworks', modules: ['Accelerate'])
else
  # Prefer system OpenBLAS (often includes LAPACK); otherwise try generic LAPACK.
  lapack_dep = dependency('openblas', required: false)
  if not lapack_dep.found()
    lapack_dep = dependency('lapack', required: true)
  endif
endif

# do not free memory between linear solvers calls
retain_memory_args = '-DLINSOLVERS_RETAIN_MEMORY'
compile_args = [
    '-Wno-implicit-function-declaration', '-Wno-unused-but-set-variable','-Wno-incompatible-function-pointer-types',
]
levmar_lib = library('levmar-2',
  dependencies: [
    lapack_dep,
  ],
  c_args: compile_args,
  sources: [
    'lm.c',
    'Axb.c',
    'misc.c',
    'lmlec.c',
    'lmbc.c',
    'lmblec.c',
    'lmbleic.c',
  ],
)

levmar_dep = declare_dependency(
  include_directories: '.',
  link_with: levmar_lib,
  dependencies: lapack_dep,
)

#demo_exe = executable('lmdemo',
#  sources: 'lmdemo.c',
#  link_with: levmar_lib,
#)
#
#test('levmar algorithm demo', demo_exe)
