#ifndef MODEL_H
#define MODEL_H

#include <QObject>
#include "XML.h"

namespace app {

class Data;

/**
 * @brief Implementation of client
 */
class Model:public QObject
{
    Q_OBJECT

public:
	Model() {
		xml_.set("<XML/>");
	};

private:
    XML xml_;

public:
	QAbstractItemModel* model() {
		return &xml_;
	}

public slots:
    void xml(unsigned int,QString xml);
};
}
#endif // MODEL_H
