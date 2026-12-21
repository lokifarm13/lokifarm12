#include <ftxui/component/component.hpp>
#include <ftxui/component/screen_interactive.hpp>
#include <ftxui/dom/elements.hpp>

#include <chrono>
#include <cmath>

int main() {
    using namespace ftxui;
    using clock = std::chrono::steady_clock;

    auto screen = ScreenInteractive::TerminalOutput();
    auto leave = Button("Exit", screen.ExitLoopClosure(), ButtonOption::Animated());
    const auto start = clock::now();

    auto panel = Renderer(leave, [&] {
        screen.RequestAnimationFrame();
        const auto seconds = std::chrono::duration<double>(clock::now() - start).count();
        const auto value = static_cast<float>(std::abs(std::fmod(seconds / 5.0 + 1.5, 2.0) - 1.0));
        return vbox({
            text("Hello from FTXUI!") | bold | color(Color::Cyan),
            separator(),
            hbox({text("Gauge: "), gauge(value) | size(WIDTH, EQUAL, 30) | color(Color::Green)}),
            separator(),
            leave->Render(),
        }) | border;
    });

    screen.Loop(panel);
}
