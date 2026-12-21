#include <FL/Fl.H>
#include <FL/Fl_Button.H>
#include <FL/Fl_Window.H>

int main(int argc, char** argv) {
    Fl_Window window(300, 180, "Привет из Docker!");
    Fl_Button button(80, 60, 140, 40, "Нажми меня!");
    window.end();
    window.show(argc, argv);
    return Fl::run();
}
