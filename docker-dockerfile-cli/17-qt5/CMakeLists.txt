cmake_minimum_required(VERSION 3.16)
project(qt5_demo LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt5 REQUIRED COMPONENTS Core Widgets)
add_executable(qt5_demo main.cpp)
target_link_libraries(qt5_demo PRIVATE Qt5::Core Qt5::Widgets)
