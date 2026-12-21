cmake_minimum_required(VERSION 3.16)
project(qt6_demo LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Widgets)
add_executable(qt6_demo main.cpp)
target_link_libraries(qt6_demo PRIVATE Qt6::Core Qt6::Widgets)
