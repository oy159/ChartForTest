import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects
import "components" as Components

// 导入C++模块以使用ChartBackend
import ChartTest

// 使用新的 QML 组件化架构展示 EAreaChart 的多种用法
ApplicationWindow {
    id: window
    width: 1200
    height: 900
    visible: true
    title: "EAreaChart Examples"
    color: "#f0f2f5"

    Components.ETheme { id: theme }

    // 实例化 C++ 后端类
    ChartBackend {
        id: chartBackend
    }

    ScrollView {
        anchors.fill: parent
        contentWidth: availableWidth
        contentHeight: mainLayout.height + 40

        ColumnLayout {
            id: mainLayout
            width: parent.width - 40
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 20
            spacing: 20

            Text {
                text: "EAreaChart 组件使用示例"
                font.pixelSize: 24
                font.bold: true
                color: theme.textColor
                Layout.alignment: Qt.AlignHCenter
            }

            // ---------------------------------------------------------
            // 示例 1：基础用法 (使用组件内默认数据)
            // ---------------------------------------------------------
            Text {
                text: "1. 基础用法 (默认数据)"
                font.pixelSize: 18; font.bold: true; color: theme.textColor
            }

            Components.EAreaChart {
                Layout.fillWidth: true
                Layout.preferredHeight: 400
                Layout.alignment: Qt.AlignHCenter

                lineStyle: EAreaChart.LineStyle.Linear

                title: "年度销售趋势"
                subtitle: "默认平滑曲线展示"
            }

            // ---------------------------------------------------------
            // 示例 2：自定义单系列数据 (QML中定义)
            // ---------------------------------------------------------
            Text {
                text: "2. 自定义单系列数据 (QML数组)"
                font.pixelSize: 18; font.bold: true; color: theme.textColor
            }

            Components.EAreaChart {
                Layout.preferredWidth: 600
                Layout.preferredHeight: 350
                Layout.alignment: Qt.AlignHCenter

                title: "用户增长"
                subtitle: "线性折线图模式"
                lineStyle: 1 // Linear style

                // 单系列数据的简便写法
                dataPoints: [
                    {month: "Week 1", value: 45, label: "W1"},
                    {month: "Week 2", value: 88, label: "W2"},
                    {month: "Week 3", value: 65, label: "W3"},
                    {month: "Week 4", value: 120, label: "W4"}
                ]
            }

            // ---------------------------------------------------------
            // 示例 3：多系列数据 (对比图表)
            // ---------------------------------------------------------
            Text {
                text: "3. 多系列对比数据"
                font.pixelSize: 18; font.bold: true; color: theme.textColor
            }

            Components.EAreaChart {
                Layout.preferredWidth: 800
                Layout.preferredHeight: 400
                Layout.alignment: Qt.AlignHCenter

                title: "产品 A vs 产品 B"
                subtitle: "上半年性能对比"

                // 多系列数据结构
                dataSeries: [
                    {
                        name: "Product A",
                        color: "#FF5733",
                        data: [
                            {month: "Jan", value: 200, label: "Jan"},
                            {month: "Feb", value: 340, label: "Feb"},
                            {month: "Mar", value: 280, label: "Mar"},
                            {month: "Apr", value: 430, label: "Apr"},
                            {month: "May", value: 390, label: "May"},
                        ]
                    },
                    {
                        name: "Product B",
                        color: "#33C1FF",
                        data: [
                            {month: "Jan", value: 150, label: "Jan"},
                            {month: "Feb", value: 240, label: "Feb"},
                            {month: "Mar", value: 380, label: "Mar"},
                            {month: "Apr", value: 310, label: "Apr"},
                            {month: "May", value: 450, label: "May"},
                        ]
                    }
                ]
            }

            // ---------------------------------------------------------
            // 示例 4：大量数据 + 自动滚动与交互
            // ---------------------------------------------------------
            Text {
                text: "4. 大量数据 (自动滚动, 滚轮缩放/平移)"
                font.pixelSize: 18
                color: theme.textColor
                Layout.topMargin: 20
            }

            Components.EAreaChart {
                Layout.preferredWidth: 800
                Layout.preferredHeight: 400
                Layout.alignment: Qt.AlignHCenter
                title: "Real-time Traffic"
                subtitle: "Use mouse wheel to zoom/scroll"

                // 启用缩放与滚动
                zoomEnabled: true
                scrollEnabled: true
                autoScroll: true
                maxVisiblePoints: 10 // 初始只显示10个点

                // 使用自定义数据点
                dataPoints: []

                Component.onCompleted: {
                    // 初始化一些数据
                    var points = [];
                    for(var i=0; i<20; i++) {
                        points.push({
                            month: i + "s",
                            value: Math.floor(Math.random() * 100),
                            label: "T+" + i
                        });
                    }
                    dataPoints = points;
                }

                // 定时添加数据模拟实时图表
                Timer {
                    interval: 1000
                    running: true
                    repeat: true
                    onTriggered: {
                        var lastIndex = parent.dataPoints.length;
                        var newValue = Math.floor(Math.random() * 150) + 100;

                        var newPoint = {
                            month: lastIndex + "s",
                            value: newValue,
                            label: "T+" + lastIndex
                        };

                        // QML数组更新需要重新赋值触发变更信号，或者使用 push 后手动通知
                        // 这里采用简单的重新赋值方式，对于大量数据可能需要更优化的C++模型
                        var currentData = Array.from(parent.dataPoints);
                        currentData.push(newPoint);
                        parent.dataPoints = currentData;
                    }
                }
            }
        }
    }
}



