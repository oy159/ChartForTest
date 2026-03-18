#ifndef CHARTBACKEND_H
#define CHARTBACKEND_H

#include <QObject>
#include <QVariant>
#include <QColor>
#include <QtQml/qqml.h>
#include <QTimer>

class ChartBackend : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    Q_PROPERTY(QVariantList areaChartData READ areaChartData NOTIFY areaChartDataChanged)

public:
    explicit ChartBackend(QObject *parent = nullptr);

    QVariantList areaChartData() const;

signals:
    void areaChartDataChanged();

private slots:
    void handleTimeout();

private:
    void initializeData();
    QVariantList m_seriesList;
    QTimer *m_timer;
    int m_counter;
};

#endif // CHARTBACKEND_H
