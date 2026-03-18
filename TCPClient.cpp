#include "TCPClient.h"
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <unistd.h>
#include <fcntl.h>
#include <cerrno>
#include <cstring>
#include <iostream>
#include <string>
#include <QDebug>

TCPClient::TCPClient(QObject *parent) : QObject(parent), m_sockfd(-1), m_connected(false), m_readThread(nullptr), m_keepReading(false) {
}

TCPClient::~TCPClient() {
    disconnect();
}

void TCPClient::connect(const QString &ip, int port) {
    disconnect();

    m_connected = false;
    m_keepReading = false;
    m_sockfd = -1;

    int sockfd = socket(AF_INET, SOCK_STREAM, 0);
    if (sockfd < 0) {
        emit errorOccurred("Failed to create socket: " + QString::fromStdString(strerror(errno)));
        return;
    }

    sockaddr_in serv_addr;
    memset(&serv_addr, 0, sizeof(serv_addr));
    serv_addr.sin_family = AF_INET;
    serv_addr.sin_port = htons(port);

    if(inet_pton(AF_INET, ip.toStdString().c_str(), &serv_addr.sin_addr) <= 0) {
        emit errorOccurred("Invalid address/ Address not supported");
        close(sockfd);
        return;
    }

    if (::connect(sockfd, (struct sockaddr *)&serv_addr, sizeof(serv_addr)) < 0) {
        emit errorOccurred("Connection failed: " + QString::fromStdString(strerror(errno)));
        close(sockfd);
        return;
    }

    m_sockfd = sockfd;
    m_connected = true;
    m_keepReading = true;

    if (m_readThread) {
        if (m_readThread->joinable())
            m_readThread->join();
        delete m_readThread;
    }
    m_readThread = new std::thread(&TCPClient::readLoop, this);

    emit connected();
}

void TCPClient::disconnect() {
    m_keepReading = false;

    if (m_sockfd >= 0) {
        shutdown(m_sockfd, SHUT_RDWR);
        close(m_sockfd);
        m_sockfd = -1;
    }

    if (m_readThread) {
         if (m_readThread->joinable())
             m_readThread->join();
         delete m_readThread;
         m_readThread = nullptr;
    }

    if (m_connected) {
        m_connected = false;
        emit disconnected();
    }
}

void TCPClient::send(const QString &command) {
    if (!m_connected || m_sockfd < 0) {
        emit errorOccurred("Not connected");
        return;
    }

    QString finalCmd = command;
    if (!finalCmd.endsWith('\n')) {
        finalCmd.append('\n');
    }

    std::string data = finalCmd.toStdString();
    ssize_t sent = ::send(m_sockfd, data.c_str(), data.length(), 0);

    if (sent < 0) {
        emit errorOccurred("Send failed: " + QString::fromStdString(strerror(errno)));
    }
}

bool TCPClient::isConnected() const {
    return m_connected;
}

void TCPClient::ack() {
    send("*IDN?");
    _ack = true;
}


void TCPClient::readLoop() {
    const int bufferSize = 4096;
    char buffer[bufferSize];

    while (m_keepReading && m_sockfd >= 0) {
        ssize_t bytesRead = ::recv(m_sockfd, buffer, bufferSize - 1, 0);

        if (bytesRead > 0) {
            buffer[bytesRead] = '\0';
            QString dataStr = QString::fromUtf8(buffer);
            if (!_ack)
                QMetaObject::invokeMethod(this, "dataReceived", Qt::QueuedConnection, Q_ARG(QString, dataStr));
            else {
                _ack = false;
                qDebug() << "Received ACK response:" << dataStr.trimmed();
            }
        } else if (bytesRead == 0) {
            if (m_keepReading) {
                 emit errorOccurred("Server closed connection");
                 m_connected = false;
                 QMetaObject::invokeMethod(this, "disconnected", Qt::QueuedConnection);
            }
            break;
        } else {
            if (errno == EINTR) continue;
            if (m_keepReading) {
                QString errStr = QString::fromStdString(strerror(errno));
                QMetaObject::invokeMethod(this, "errorOccurred", Qt::QueuedConnection, Q_ARG(QString, "Read error: " + errStr));
                m_connected = false;
                QMetaObject::invokeMethod(this, "disconnected", Qt::QueuedConnection);
            }
            break;
        }
    }
}

