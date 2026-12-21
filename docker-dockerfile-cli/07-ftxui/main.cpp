#include <ftxui/component/component.hpp>
#include <ftxui/component/screen_interactive.hpp>

#include <iostream>
#include <string>
#include <vector>

int main() {
    using namespace ftxui;
    auto screen = ScreenInteractive::TerminalOutput();
    const std::vector<std::string> items{"Файл", "Правка", "Вид", "Справка"};
    int selected = 0;
    auto options = MenuOption::Vertical();
    options.on_enter = screen.ExitLoopClosure();

    screen.Loop(Menu(&items, &selected, options));
    std::cout << "Вы выбрали пункт " << selected + 1 << '\n';
}
