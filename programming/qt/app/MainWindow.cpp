#include "MainWindow.h"
#include "ui_MainWindow.h"
#include <QTreeView>
#include <QMenuBar>
#include "Model.h"
#include "Data.h"

using app::Model;
using app::Data;

MainWindow::MainWindow(QWidget *parent) :
    QMainWindow(),
    ui(new Ui::MainWindow),
    source(NULL),
    view(new QTreeView(this))
{
    ui->setupUi(this);
    setCentralWidget(view);
    //    view->setItemDelegateForColumn(0, &trd);
    //view.setModel(&proxy);
    //proxy.setFilterRegExp(QRegExp("S*", Qt::CaseInsensitive));
    //proxy.setFilterKeyColumn(-1);
    //proxy.setSourceModel(&model);
}

MainWindow::~MainWindow()
{
    delete ui;
}

/**
  * @details load data from source into table view model
  */

void MainWindow::setModel(QAbstractItemModel *model)
{
    if (source!=model)
    {
        view->setModel(NULL);

        if (source)
        {
            QObject::disconnect(source, 0, this, 0);
        }

        source=model;


        view->setModel(source);
    }
}

int main(int argc, char *argv[])
{
    QApplication app(argc, argv);

    Model model;
	Data data;

    MainWindow win;
    QAction act("&New", &win);
    QMenu *fileMenu = win.menuBar()->addMenu("&File");
    fileMenu->addAction(&act);

    QObject::connect(&act, SIGNAL(triggered()), &data, SLOT(triggered()));
	QObject::connect(&data, SIGNAL(xml(unsigned int, QString)), &model, SLOT(xml(unsigned int, QString)));

    win.setModel(model.model());
	act.trigger();
    win.show();
    win.update();
    app.exec();
}
