
#include "Model.h"
#include <QXmlFormatter>
#include <QBuffer>
#include <QXmlQuery>
#include <QXmlSchema>
#include <QXmlSchemaValidator>

namespace app {
/**
  * @brief format xml string
  */
QString format (QString xml)
{

    {
        QXmlSchema schema;

        {
            QByteArray data( "<?xml version=\"1.0\" encoding=\"UTF-8\"?>"
                         "<xsd:schema "
                         "xmlns:xsd=\"http://www.w3.org/2001/XMLSchema\">"
                         "</xsd:schema>" );
            schema.load(data);

            Q_ASSERT (schema.isValid());
            QXmlSchemaValidator validator(schema);
            QByteArray doc=xml.toUtf8();
            QBuffer buffer(&doc);
            buffer.open(QIODevice::ReadOnly);
            if (validator.validate(&buffer))
            {
                qDebug( "instance document is valid");
            }
            else
            {
                qDebug("instance document is invalid");
            }
        }
    }
    {
        QByteArray data(xml.toUtf8());
        QBuffer buffer(&data),out;
        buffer.open(QIODevice::ReadOnly);
        out.open(QIODevice::ReadWrite);

        QXmlQuery query;
        query.setFocus(&buffer);
        query.setQuery(".");
        Q_ASSERT(query.isValid());

        QXmlFormatter formatter(query, &out);
        query.evaluateTo(&formatter);
        out.reset();

        data=out.readAll();
        buffer.close();
        out.close();
        formatter.outputDevice()->close();
        return QString::fromUtf8(data);
    }

}

void Model::xml(unsigned int,QString xml)
{
    xml_.set(xml);
}

}
