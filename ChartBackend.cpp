#include "ChartBackend.h"
#include <QRandomGenerator>
#include <QTimer>

ChartBackend::ChartBackend(QObject *parent)
    : QObject(parent), m_counter(0), m_timer(new QTimer(this))
{
    initializeData();

    // 设置定时器每秒触发一次
    connect(m_timer, &QTimer::timeout, this, &ChartBackend::handleTimeout);
    m_timer->start(1000);
}

void ChartBackend::initializeData()
{
    // 初始化数据结构
    m_seriesList.clear();

    // 系列 1：桌面端访问量
    QVariantMap series1;
    series1["type"] = "area";
    series1["name"] = "Desktop Visit";
    series1["lineColor"] = QColor("#007BFF");
    series1["fillColor"] = QColor(0, 123, 255, 50);

    QVariantList data1;
    data1.append(QVariantMap{{"label", "T-5"}, {"value", 50}});
    data1.append(QVariantMap{{"label", "T-4"}, {"value", 85}});
    data1.append(QVariantMap{{"label", "T-3"}, {"value", 120}});
    data1.append(QVariantMap{{"label", "T-2"}, {"value", 90}});
    data1.append(QVariantMap{{"label", "T-1"}, {"value", 60}});
    data1.append(QVariantMap{{"label", "T-0"}, {"value", 110}});

    series1["data"] = data1;
    m_seriesList.append(series1);
}

QVariantList ChartBackend::areaChartData() const
{
    return m_seriesList;
}

void ChartBackend::handleTimeout()
{
    if (m_seriesList.isEmpty()) return;

    m_counter++;
    QString newLabel = QString("T+%1").arg(m_counter);
    int newValue = QRandomGenerator::global()->bounded(50, 200);

    // 更新系列1的数据
    QVariantMap series1 = m_seriesList[0].toMap();
    QVariantList data1 = series1["data"].toList();

    // 添加新数据
    data1.append(QVariantMap{{"label", newLabel}, {"value", newValue}});

    // 更新回保存的数据结构
    series1["data"] = data1;
    m_seriesList[0] = series1;

    // 发送信号通知 QML 更新
    emit areaChartDataChanged();
}
