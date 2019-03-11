#include <QItemDelegate>
#include <QStyle>
#include <QPainter>

namespace app
{
class PixmapDelegate: public QItemDelegate
{
    void paint(QPainter *painter, const QStyleOptionViewItem &option, const QModelIndex &index) const
    {
        QRectF source(0.0, 0.0, 100.0, 70.0);
        QRectF target(option.rect.x() + 5, option.rect.y() + 5, 90.0, 65.0);
        painter->drawPixmap(target, QPixmap(index.data().toString()), source);
        QPen pen(painter->pen());
        painter->setPen(Qt::gray);
        painter->drawText(target, Qt::AlignCenter, QString::number(index.row()));
        painter->setPen(pen);
    }
    QSize sizeHint(const QStyleOptionViewItem &, const QModelIndex &) const
    {
        return QSize(100, 70);
    }
};
}
