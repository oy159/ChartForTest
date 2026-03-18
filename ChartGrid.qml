import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "components" as Components
import ChartTest // 如果需要后端数据

ApplicationWindow {
    id: window
    width: 1200
    height: 900
    visible: true
    title: "10 Charts Grid Layout"
    color: "#f0f2f5"

    Components.ETheme { id: theme }

    // =========================================================
    // === 暴露给 C++ 的数据接口 ===
    // =========================================================

    /**
     * 接口1: 清空指定图表的数据
     * @param chartIndex (int) 图表索引 (0-9)
     */
    function clearData(chartIndex) {
        if (chartIndex >= 0 && chartIndex < chartRepeater.count) {
            chartRepeater.itemAt(chartIndex).dataPoints = [];
        }
        else {
            console.warn("Chart index out of range: " + chartIndex);
        }
    }

    /**
     * 接口2: 设置指定图表的一组完整数据
     * @param chartIndex (int) 图表索引
     * @param data (QVariantList/Array) 数据数组，格式：[{month: "Jan", value: 10, label: "Jan"}, ...]
     */
    function setAllData(chartIndex, data) {
        if (chartIndex >= 0 && chartIndex < chartRepeater.count) {
            chartRepeater.itemAt(chartIndex).dataPoints = data;
        }
    }

    /**
     * 接口3: 向指定图表添加一个数据点
     * @param chartIndex (int) 图表索引
     * @param point (QVariantMap/Object) 单个点数据，格式：{month: "Feb", value: 20, label: "Feb"}
     */
    function addDataPoint(chartIndex, point) {
        if (chartIndex >= 0 && chartIndex < chartRepeater.count) {
            var chart = chartRepeater.itemAt(chartIndex);

            // 在 QML 中，如果直接修改数组内容而不改变引用，属性绑定可能不会触发。
            // 稳妥的做法是创建一个新数组副本，添加数据后重新赋值。
            var tempArray = [];
            if (chart.dataPoints) {
                for (var i = 0; i < chart.dataPoints.length; i++) {
                    tempArray.push(chart.dataPoints[i]);
                }
            }
            tempArray.push(point);

            // 重新赋值触发更新
            chart.dataPoints = tempArray;
        }
    }
    // =========================================================


    ScrollView {
        anchors.fill: parent
        // 确保垂直滚动
        contentWidth: availableWidth
        contentHeight: gridLayout.height + 60

        GridLayout {
            id: gridLayout
            anchors.top: parent.top
            anchors.topMargin: 30
            // 限制网格宽度并居中
            width: parent.width - 40
            anchors.horizontalCenter: parent.horizontalCenter

            // 设置为3列，这样前9个填满3行，第10个在第4行
            columns: 3
            columnSpacing: 20
            rowSpacing: 20

            Repeater {
                id: chartRepeater
                model: 9 // 生成10张图表

                delegate: Components.EAreaChart {
                    id: chart
                    dataSeries: []

                    readonly property bool isLastItem: index === 9

                    // === 布局逻辑 ===
                    Layout.columnSpan: isLastItem ? 3 : 1
                    Layout.fillWidth: !isLastItem
                    // Layout.alignment: Qt.AlignFill
                    Layout.preferredWidth: isLastItem ? (gridLayout.width - (gridLayout.columns - 1) * gridLayout.columnSpacing) / gridLayout.columns : -1
                    Layout.preferredHeight: 320

                    // === 图表内容 ===
                    title: "Chart " + (index + 1)
                    subtitle: isLastItem ? "Summary Data (Centered)" : ""

                    lineStyle: Components.EAreaChart.LineStyle.Smooth
                    backgroundColor: theme.secondaryColor



                    MouseArea {
                        anchors.fill: parent
                        // 【关键】只拦截右键，让左键、悬停和滚轮事件穿透到底层图表
                        acceptedButtons: Qt.RightButton

                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton) {
                                contextMenu.popup()
                            }
                        }
                    }

                    Menu {
                        id: contextMenu

                        MenuItem {
                            text: "刷新数据 (Reload)"
                            onTriggered: {
                                console.log("Custom Event: Reloading chart " + index);
                                // 自定义逻辑：模拟生成一组新数据并调用上层接口
                                var points = [];
                                var base = 20 + Math.random() * 80;
                                for(var i=0; i<6; i++) {
                                    points.push({
                                        month: "R" + (i+1),
                                        value: Math.floor(base + Math.random() * 60 - 30),
                                        label: "Reload " + (i+1)
                                    });
                                }
                                window.setAllData(index, points);
                            }
                        }

                        MenuItem {
                            text: "清空数据 (Clear)"
                            onTriggered: {
                                // 自定义逻辑：调用上层清空接口
                                window.clearData(index);
                            }
                        }

                        MenuItem {
                            text: "添加一个随机点 (Add Point)"
                            onTriggered: {
                                var val = Math.floor(Math.random() * 100);
                                window.addDataPoint(index, {
                                    month: "New",
                                    value: val,
                                    label: "Added " + val
                                });
                            }
                        }

                        MenuSeparator {}

                        MenuItem {
                            text: "重置视图 (Reset View)"
                            onTriggered: {
                                // 直接操作图表属性
                                chart.maxVisiblePoints = 0; // 0通常表示显示全部
                                chart.scrollOffset = 0;
                            }
                        }
                    }

                    // 初始为空，由 C++ 或 onCompleted 控制
                    dataPoints: []

                    Component.onCompleted: {
                        // 仅为了演示效果初始化生成一些随机数据
                        // 实际对接 C++ 时，C++ 可能会随后调用 setAllData 覆盖这些数据
                        var points = [];
                        var base = 50 + Math.random() * 100;
                        for(var i=0; i<0; i++) {
                            points.push({
                                month: "M" + (i+1),
                                value: Math.floor(base + Math.random() * 50 - 25),
                                label: "Month " + (i+1)
                            });
                        }
                        dataPoints = points;

                        // 交互设置
                        if (isLastItem) {
                            maxVisiblePoints = 0 // 显示全部
                            autoScroll = false
                        } else {
                            maxVisiblePoints = 0
                        }
                    }
                }
            }
        }
    }
}




