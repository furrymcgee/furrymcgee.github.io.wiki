#ifndef MAINWINDOW_H
#define MAINWINDOW_H
#include <QMainWindow>
#include <QSortFilterProxyModel>
#include <QStandardItemModel>
#include <QAbstractItemView>

namespace Ui {
class MainWindow;
}

class   MainWindow : public QMainWindow
{
    Q_OBJECT

public:
    MainWindow(QWidget *parent = 0);
    ~MainWindow();

    void setModel(QAbstractItemModel * model);

private:
    Ui::MainWindow *ui;
    QAbstractItemModel *source;
    QSortFilterProxyModel proxy;
    QStandardItemModel model;
    QAbstractItemView* view;
};

#endif // MAINWINDOW_H
