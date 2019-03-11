#ifndef DATA_H
#define DATA_H
#include <QObject>

namespace app {
class Data : public QObject
{
    Q_OBJECT

public:
	Data(){}

signals:
    void xml(unsigned int, QString);

public slots:
    void triggered()
    {
        emit xml(0,
			"<XML>"
			"	<Sequence Name='A'>"
			"		<Element Number='0' Text='zero' Attribute='1'/>"
			"	</Sequence>"
			"	<Sequence Name='B'>"
			"		<Element Number='1' Text='lorem ipsum' Attribute='0'/>"
			"		<Element Number='2' Text='lorem ipsum' Attribute='0'/>"
			"	</Sequence>"
			"	<Sequence Name='C'>"
			"		<Element Number='3' Text='one' Attribute='1'/>"
			"		<Element Number='4' Text='two' Attribute='0'/>"
			"		<Element Number='5' Text='three' Attribute='1'/>"
			"	</Sequence>"
			"</XML>"
		);
    }
};
}

#endif // DATA_H
