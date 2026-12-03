cmake_minimum_required(VERSION 3.25)
project(WithlandInstalledConsumer LANGUAGES CXX)

find_package(WithlandCore CONFIG REQUIRED)
add_executable(withland_installed_test ../main.cpp)
target_link_libraries(withland_installed_test PRIVATE Withland::WithlandCore)

enable_testing()
add_test(NAME withland_installed_smoke COMMAND withland_installed_test)
