#ifndef CHARTFORTEST_TCPCLIENT_H
#define CHARTFORTEST_TCPCLIENT_H

#include <QObject>
#include <thread>
#include <atomic>

class TCPClient : public QObject {
    Q_OBJECT
public:
    explicit TCPClient(QObject *parent = nullptr);
    ~TCPClient();

    Q_INVOKABLE void connect(const QString &ip, int port);
    Q_INVOKABLE void disconnect();
    Q_INVOKABLE void send(const QString &command);
    Q_INVOKABLE bool isConnected() const;
    Q_INVOKABLE void ack();
    // Q_INVOKABLE double getTemp();

signals:
    void connected();
    void disconnected();
    void errorOccurred(const QString &errorMsg);
    void dataReceived(const QString &data);

private:
    int m_sockfd;
    std::atomic<bool> m_connected;
    std::thread *m_readThread;
    std::atomic<bool> m_keepReading;
    std::atomic<bool> _ack = false;

   void readLoop();
};

#endif //CHARTFORTEST_TCPCLIENT_H
