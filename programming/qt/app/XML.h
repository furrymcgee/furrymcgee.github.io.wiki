#ifndef XML_H
#define XML_H
#include <QAbstractItemModel>
#include <QStringList>

namespace app
{
    /**
     * @brief QAbstractItemModel of xml data
     */
    class XML: public QAbstractItemModel
    {
    public:
        /**
         * @brief Constructs XML of the model
         *
         */
        XML();

        /**
         * @brief Sets new model data
         */
        void set(QString xml);

    private:
        QByteArray xml_;
        QStringList headers_;
        QModelIndex index(int row, int column, const QModelIndex &parent) const;
        QModelIndex parent(const QModelIndex &child) const;
        int rowCount(const QModelIndex &parent) const;
        int columnCount(const QModelIndex &parent) const;
        QVariant data(const QModelIndex &index, int role) const;
        QVariant headerData(int section, Qt::Orientation orientation, int role) const;
        bool hasChildren(const QModelIndex &parent) const;
    };
}
;

#endif // XML_H
