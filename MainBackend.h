//
// Created by oycr on 2026/3/17.
//

#ifndef CHARTFORTEST_MAINBACKEND_H
#define CHARTFORTEST_MAINBACKEND_H

#include "QObject.h"
#include "mutex"
#include "thread"


#include "TCPClient.h"

static std::mutex instanceMutex;

#define getMainBackend() MainBackend::instance()

class MainBackend : public QObject {
    Q_OBJECT
public:
    static MainBackend *instance(QObject *chartGridQml = nullptr) {
        std::lock_guard<std::mutex> lock(instanceMutex);
        static MainBackend *instance = nullptr;
        if (!instance) {
            instance = new MainBackend(chartGridQml);
        }
        return instance;
    }

    // === 任务控制接口 ===
    Q_INVOKABLE void startTask(int index);
    Q_INVOKABLE void stopTask(int index);   // 停止并保存数据
    Q_INVOKABLE void resetTask(int index);  // 重置状态和计数

    // 设置采集频率 (ms)
    Q_INVOKABLE void setTaskInterval(int ms) { _taskIntervalMs = ms; }


private:
    explicit MainBackend(QObject *chartGridQml);
    ~MainBackend();
    void startServer();
    std::shared_ptr<QObject *> _chartGridQml;

    int _cnt = 0;

    std::vector<std::thread> _threads;
    std::vector<TCPClient *> _tcpClients;

    std::vector<std::unique_ptr<std::atomic<bool>>> _taskRunning; // 控制任务暂停/运行
    std::vector<std::unique_ptr<std::atomic<bool>>> _threadExit;  // 控制线程生命周期

    std::vector<int> _counters; // 每个通道的计数器

    int _taskIntervalMs = 1000; // 默认 1秒一次

    void setDataSeriesData(int chartId, const QVariant &dataList);
    void clearData(int chartId);
    void addPoint(int chartId, const QVariant &point);
    void saveData(int chartId);
};


#endif //CHARTFORTEST_MAINBACKEND_H