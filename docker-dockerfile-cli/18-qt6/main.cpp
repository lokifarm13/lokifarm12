#include <QApplication>
#include <QLabel>
#include <QPushButton>
#include <QVBoxLayout>
#include <QWidget>

int main(int argc, char* argv[]) {
    QApplication app(argc, argv);
    QWidget window;
    window.setWindowTitle(QStringLiteral("Фиксированное окно с кнопкой"));
    window.setFixedSize(400, 200);

    auto* layout = new QVBoxLayout(&window);
    auto* label = new QLabel(QStringLiteral("Привет из Docker-контейнера с Qt6!"));
    label->setAlignment(Qt::AlignCenter);
    layout->addWidget(label);

    auto* button = new QPushButton(QStringLiteral("Нажми меня"));
    button->setFixedSize(120, 30);
    layout->addWidget(button, 0, Qt::AlignCenter);
    window.show();
    return app.exec();
}
