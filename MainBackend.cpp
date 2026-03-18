//
// Created by oycr on 2026/3/17.
//

#include "MainBackend.h"
#include <QVariant>
#include <QTimer>

static std::vector<std::string> ips = {
    "192.168.1.2",
    // "192.168.1.3",
    // "192.168.1.4",
    // "192.168.1.5",
    // "192.168.1.6",
    // "192.168.1.7",
    // "192.168.1.8",
    // "192.168.1.9",
    // "192.168.1.10",
    // "192.168.1.11"
};

MainBackend::MainBackend(QObject *chartGridQml) : _chartGridQml(std::make_shared<QObject *>(chartGridQml)){
    int clientCount = ips.size();
    _threads.resize(clientCount);
    _tcpClients.resize(clientCount);
    _counters.resize(clientCount, 0);

    // 初始化原子标志位
    for(int i=0; i<clientCount; ++i) {
        _taskRunning.push_back(std::make_unique<std::atomic<bool>>(false));
        _threadExit.push_back(std::make_unique<std::atomic<bool>>(false));
    }
}

MainBackend::~MainBackend() {
    // 析构时安全退出所有线程
    for (size_t i = 0; i < _threadExit.size(); ++i) {
        *_threadExit[i] = true; // 通知线程退出循环
        if (_threads[i].joinable()) {
            _threads[i].join();
        }
    }
}

void MainBackend::startServer() {
    for (int i = 0; i < ips.size(); ++i) {
        _tcpClients[i] = new TCPClient();
        connect(_tcpClients[i], &TCPClient::connected, this, [i]() {
            qDebug() << "TCP Client(" << i << ") connected successfully.";
        });

        connect(_tcpClients[i], &TCPClient::errorOccurred, this, [i](const QString &errorMsg) {
            qDebug() << "TCP Client(" << i <<") error:" << errorMsg;
        });

        connect(_tcpClients[i], &TCPClient::dataReceived, this, [this, i](const QString &data) {
            QString cleanData = data.trimmed();

            bool ok;
            double temperature = cleanData.toDouble(&ok);

            if (ok) {
                qDebug() << "TCP Client(" << i <<"): " << "Parsed Temperature:" << temperature << "°C";
                // TODO: 在这里调用 setDataSeriesData 或发射信号更新 UI
                // 例如: updateChartWithTemp(temperature);
                if (*_taskRunning[i]) {

                }

            } else {
                qDebug() << "TCP Client(" << i <<") received raw data:" << cleanData;
            }
        });


        // thread
        _threads[i] = std::thread([this, i]() {
            _tcpClients[i]->connect(QString::fromStdString(ips[i]), 5025);
            if (!_tcpClients[i]->isConnected()) {
                return;
            }
            _tcpClients[i]->ack();
            _tcpClients[i]->send("MEAS:TEMP? TCouple,K");
            std::this_thread::sleep_for(std::chrono::milliseconds(100));
            // task();
            while (!*_threadExit[i]) { //只要不销毁 MainBackend，线程就一直活著
               if (*_taskRunning[i]) {
                   // --- A. 运行状态: 发送指令 ---
                   _tcpClients[i]->send("READ?");

                   std::this_thread::sleep_for(std::chrono::milliseconds(_taskIntervalMs));
               } else {
                   // --- B. 暂停状态: 空闲等待 ---
                   // 降低 CPU 占用，每 100ms 检查一次是否被唤醒
                   std::this_thread::sleep_for(std::chrono::milliseconds(100));
               }
           }

           // 线程退出前的清理（如果需要）
           _tcpClients[i]->disconnect();

        });
    }
}

void MainBackend::setDataSeriesData(int chartId, const QVariant &dataList) {
    QMetaObject::invokeMethod(*_chartGridQml, "setAllData", Q_ARG(QVariant, QVariant(chartId)),
                              Q_ARG(QVariant, dataList));
}

void MainBackend::clearData(int chartId) {
    QMetaObject::invokeMethod(*_chartGridQml, "clearData", Q_ARG(QVariant, QVariant(chartId)));
}

void MainBackend::addPoint(int chartId, const QVariant &point) {
    QMetaObject::invokeMethod(*_chartGridQml, "addDataPoint", Q_ARG(QVariant, QVariant(chartId)),
                              Q_ARG(QVariant, point));
}

void MainBackend::saveData(int chartId) {
    // todo: accomplish this function
}
