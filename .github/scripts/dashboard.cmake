# Run one part of a build through CTest and report it to CDash, for
# slicer-ci.sh (see cdash there):
#
#   ctest -DPART=<configure|build|test> -D<variable>=<value>... -S dashboard.cmake
#
# The parts of a build are run by separate steps of a job: the first one,
# configure, starts the report, and the others add to it. Each part is
# submitted as soon as it is done, so that a build that fails shows up to
# where it got. Not being able to submit does not fail the build.
#
#   SOURCE_DIR, BINARY_DIR      the tree that is reported
#   SITE, BUILD_NAME, GROUP     where it shows on the dashboard
#   SUBMIT_URL                  https://<site>/submit.php?project=<project>
#   CONFIG                      the configuration (multi-configuration generators)
#   BUILD_COMMAND               build: the command that builds
#   TEST_DIR, PARALLEL, TIMEOUT, JUNIT, EXCLUDE, REPEAT
#                               test: as the options of ctest of the same names

set(CTEST_SOURCE_DIRECTORY "${SOURCE_DIR}")
set(CTEST_BINARY_DIRECTORY "${BINARY_DIR}")
set(CTEST_SITE "${SITE}")
set(CTEST_BUILD_NAME "${BUILD_NAME}")
set(CTEST_SUBMIT_URL "${SUBMIT_URL}")
set(CTEST_CONFIGURATION_TYPE "${CONFIG}")

set(result 0)
if(PART STREQUAL "configure")
  ctest_start(Experimental GROUP "${GROUP}")
  # The revision that is built, without changing the source tree.
  find_program(CTEST_GIT_COMMAND NAMES git)
  set(CTEST_UPDATE_VERSION_ONLY TRUE)
  ctest_update(CAPTURE_CMAKE_ERROR ignored)
  # The tree is configured already: what is reported is CMake run on it again.
  set(CTEST_CONFIGURE_COMMAND "\"${CMAKE_COMMAND}\" \"${BINARY_DIR}\"")
  ctest_configure(RETURN_VALUE result)
  set(parts Update Configure)
elseif(PART STREQUAL "build")
  ctest_start(APPEND)
  set(CTEST_BUILD_COMMAND "${BUILD_COMMAND}")
  ctest_build(RETURN_VALUE result)
  set(parts Build)
elseif(PART STREQUAL "test")
  ctest_start(APPEND)
  set(CTEST_TEST_TIMEOUT "${TIMEOUT}")
  set(options)
  if(EXCLUDE)
    list(APPEND options EXCLUDE "${EXCLUDE}")
  endif()
  if(REPEAT)
    list(APPEND options REPEAT "${REPEAT}")
  endif()
  ctest_test(BUILD "${TEST_DIR}" PARALLEL_LEVEL "${PARALLEL}" OUTPUT_JUNIT "${JUNIT}"
    ${options} RETURN_VALUE result)
  set(parts Test)
else()
  message(FATAL_ERROR "dashboard.cmake: unknown part '${PART}'")
endif()

ctest_submit(PARTS ${parts} RETRY_COUNT 3 RETRY_DELAY 20 RETURN_VALUE submitted CAPTURE_CMAKE_ERROR ignored)
if(NOT submitted EQUAL 0)
  message("::warning::The ${PART} part of ${BUILD_NAME} could not be submitted to ${SUBMIT_URL}")
endif()
if(NOT result EQUAL 0)
  message(FATAL_ERROR "${PART} failed (${result})")
endif()
