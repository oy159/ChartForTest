// EAreaChart.qml
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Effects

Rectangle {
    id: root

    width: 600
    height: 500
    color: "transparent"
    clip: false

    // 全屏状态属性，外部可绑定此属性或监听 onIsFullScreenChanged
    property bool isFullScreen: false

    // === 接口属性 & 信号 ===
    property string title: "Area Chart"
    property string subtitle: "以下是前六个月用户访问数"

    // 支持多数据系列
    property var dataSeries: [
        {
            name: "Mobile",
            color: theme.focusColor,
            data: [
                {month: "Jan", value: 120, label: "January"},
                {month: "Feb", value: 180, label: "February"},
                {month: "Mar", value: 237, label: "March"},
                {month: "Apr", value: 160, label: "April"},
                {month: "May", value: 90, label: "May"},
                {month: "Jun", value: 200, label: "June"}
            ]
        }
    ]

    // 兼容单数据系列格式
    property var dataPoints: []

    // 内部计算属性：合并的数据系列
    readonly property var effectiveDataSeries: {
        if (dataPoints && dataPoints.length > 0) {
            // 使用旧格式
            return [{
                name: "Data",
                color: theme.focusColor,
                data: dataPoints
            }]
        } else {
            // 使用新格式
            return dataSeries
        }
    }

    // === 线条样式枚举 ===
    enum LineStyle {
        Smooth,
        Linear,
        Step
    }

    property int lineStyle: EAreaChart.LineStyle.Smooth

    property color areaColor: Qt.rgba(theme.focusColor.r, theme.focusColor.g, theme.focusColor.b, 0.3)
    property color lineColor: theme.focusColor
    property color tooltipColor: theme.primaryColor
    property color tooltipTextColor: theme.textColor
    property int hoveredIndex: -1

    // === 缩放与滚动属性 ===
    property int maxVisiblePoints: 0   // 0 表示显示全部，设置正整数则移动窗口大小
    property int scrollOffset: 0       // 数据显示的起始索引
    property bool zoomEnabled: true    // 启用滚轮缩放
    property bool scrollEnabled: true  // 启用拖拽滚动
    property bool autoScroll: true     // 当有新数据时自动滚动到最右侧

    // 内部处理自动滚动
    onEffectiveDataSeriesChanged: {
        if (autoScroll && maxVisiblePoints > 0) {
            var total = (effectiveDataSeries.length > 0) ? effectiveDataSeries[0].data.length : 0;
            if (total > maxVisiblePoints) {
                scrollOffset = total - maxVisiblePoints;
            } else {
                scrollOffset = 0;
            }
        }
    }

    signal pointClicked(int index, var dataPoint)
    signal pointHovered(int index, var dataPoint)

    // === 样式属性 ===
    property bool backgroundVisible: true
    property real radius: 20
    property int fontSize: 14
    property int titleFontSize: 18
    property int subtitleFontSize: 12
    property color backgroundColor: theme.secondaryColor
    property color textColor: theme.textColor
    property color subtitleColor: Qt.darker(theme.textColor, 1.5)
    property bool shadowEnabled: true
    property color shadowColor: theme.shadowColor
    property int chartPadding: 20
    property int topPadding: 90


    states: State {
        name: "fullScreenState"
        when: root.isFullScreen
        ParentChange {
            target: root
            // 将父节点改为当前窗口的内容根节点，实现脱离原布局
            parent: root.Window.window ? root.Window.window.contentItem : null
        }
        PropertyChanges {
            target: root
            x: 0
            y: 0
            // 宽高绑定为父节点（即窗口）的大小
            width: root.parent ? root.parent.width : 0
            height: root.parent ? root.parent.height : 0
            // 确保图表在所有内容之上
            z: 999
            // 全屏时通常去除圆角更加美观
            radius: 0
            // 强制去除可能存在的外部 margin 约束
            anchors.margins: 0
        }
    }

    // 添加平滑过渡动画
    transitions: Transition {
        ParentAnimation {
            NumberAnimation {
                properties: "x,y,width,height,radius";
                duration: 300;
                easing.type: Easing.OutCubic
            }
        }
    }



    // === 计算属性 ===
    property real maxValue: {
        var max = 0;
        var series = root.effectiveDataSeries;
        for (var s = 0; s < series.length; s++) {
            var data = series[s].data;
            for (var i = 0; i < data.length; i++) {
                if (data[i].value > max) {
                    max = data[i].value;
                }
            }
        }
        return max;
    }

    property real chartWidth: width - chartPadding * 2
    property real chartHeight: height - topPadding - chartPadding - (legend.visible ? 60 : 0)

    // === 背景与阴影 ===
    Rectangle {
        id: background
        anchors.fill: parent
        radius: root.radius
        color: root.backgroundVisible ? root.backgroundColor : "transparent"

        layer.enabled: root.shadowEnabled && root.backgroundVisible
        layer.effect: MultiEffect {
            shadowEnabled: root.shadowEnabled
            shadowColor: root.shadowColor
            shadowBlur: theme.shadowBlur
            shadowHorizontalOffset: theme.shadowXOffset
            shadowVerticalOffset: theme.shadowYOffset
        }
    }

    // === 标题区域 ===
    Column {
        id: titleColumn
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 40
        spacing: 5

        Text {
            text: root.title
            font.pixelSize: root.titleFontSize
            font.bold: true
            color: root.textColor
        }

        Text {
            text: root.subtitle
            font.pixelSize: root.subtitleFontSize
            color: root.subtitleColor
        }
    }

    // === 全屏切换按钮 ===
    Rectangle {
        id: fullScreenButton
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 40
        width: 80
        height: 32
        radius: 16
        color: root.backgroundVisible ? theme.secondaryColor : "transparent"
        border.color: theme.borderColor
        border.width: root.backgroundVisible ? 1 : 0

        // 【修改】直接绑定到 root 的属性，不再自己维护局部属性
        Text {
            anchors.centerIn: parent
            text: root.isFullScreen ? "Exit Full" : "Full Screen"
            font.pixelSize: 12
            color: root.textColor
        }

        // 悬停效果
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: theme.focusColor
            opacity: fullScreenButton.hovered ? 0.1 : 0
            Behavior on opacity { NumberAnimation { duration: 200 } }
        }

        property bool hovered: false
        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            onEntered: parent.hovered = true
            onExited: parent.hovered = false
            onClicked: {
                // 【修改】切换根节点的属性
                root.isFullScreen = !root.isFullScreen
            }
        }
    }


    // === 图表区域 ===
    Item {
        id: chartArea
        anchors.fill: parent
        anchors.topMargin: root.topPadding
        anchors.margins: root.chartPadding

        // === 绘制区域图表 ===
        Canvas {
            id: chartCanvas
            anchors.fill: parent
            anchors.margins: 8  // 增加边距确保完整的圆形数据点可见
            anchors.bottomMargin: legend.visible ? 100 : 40  // 为横轴标签和图例留出空间

            // 绘制区域路径的函数
            function drawAreaPath(ctx, points, lineStyle) {
                switch(lineStyle) {
                    case EAreaChart.LineStyle.Linear:
                        // 直线连接
                        for (var i = 1; i < points.length; i++) {
                            ctx.lineTo(points[i].x, points[i].y);
                        }
                        break;
                    case EAreaChart.LineStyle.Step:
                        // 阶梯连接
                        for (var j = 1; j < points.length; j++) {
                            ctx.lineTo(points[j].x, points[j-1].y); // 水平线
                            ctx.lineTo(points[j].x, points[j].y);   // 垂直线
                        }
                        break;
                    case EAreaChart.LineStyle.Smooth:
                    default:
                        // 平滑曲线 - 使用Catmull-Rom样条
                        if (points.length > 2) {
                            // 第一段：从第一个点到第二个点
                            var cp1x = points[0].x + (points[1].x - points[0].x) * 0.25;
                            var cp1y = points[0].y;
                            var cp2x = points[1].x - (points[2].x - points[0].x) * 0.25;
                            var cp2y = points[1].y - (points[2].y - points[0].y) * 0.25;
                            ctx.bezierCurveTo(cp1x, cp1y, cp2x, cp2y, points[1].x, points[1].y);

                            // 中间段：使用Catmull-Rom样条
                            for (var k = 2; k < points.length - 1; k++) {
                                var p0 = points[k-2];
                                var p1 = points[k-1];
                                var p2 = points[k];
                                var p3 = points[k+1];

                                // Catmull-Rom控制点计算
                                var cp1x_cat = p1.x + (p2.x - p0.x) / 6;
                                var cp1y_cat = p1.y + (p2.y - p0.y) / 6;
                                var cp2x_cat = p2.x - (p3.x - p1.x) / 6;
                                var cp2y_cat = p2.y - (p3.y - p1.y) / 6;

                                ctx.bezierCurveTo(cp1x_cat, cp1y_cat, cp2x_cat, cp2y_cat, p2.x, p2.y);
                            }

                            // 最后一段：到最后一个点
                            if (points.length > 2) {
                                var lastIdx = points.length - 1;
                                var cp1x_last = points[lastIdx-1].x + (points[lastIdx].x - points[lastIdx-2].x) * 0.25;
                                var cp1y_last = points[lastIdx-1].y + (points[lastIdx].y - points[lastIdx-2].y) * 0.25;
                                var cp2x_last = points[lastIdx].x - (points[lastIdx].x - points[lastIdx-1].x) * 0.25;
                                var cp2y_last = points[lastIdx].y;
                                ctx.bezierCurveTo(cp1x_last, cp1y_last, cp2x_last, cp2y_last, points[lastIdx].x, points[lastIdx].y);
                            }
                        } else if (points.length === 2) {
                            // 只有两个点时，使用简单的二次曲线
                            var midX = (points[0].x + points[1].x) / 2;
                            var midY = (points[0].y + points[1].y) / 2;
                            ctx.quadraticCurveTo(midX, points[0].y, points[1].x, points[1].y);
                        } else {
                            // 只有一个点时，直接连线
                            ctx.lineTo(points[0].x, points[0].y);
                        }
                        break;
                }
            }

            // 绘制线条路径的函数
            function drawLinePath(ctx, points, lineStyle) {
                switch(lineStyle) {
                    case EAreaChart.LineStyle.Linear:
                        // 直线连接
                        for (var i = 1; i < points.length; i++) {
                            ctx.lineTo(points[i].x, points[i].y);
                        }
                        break;
                    case EAreaChart.LineStyle.Step:
                        // 阶梯连接
                        for (var j = 1; j < points.length; j++) {
                            ctx.lineTo(points[j].x, points[j-1].y); // 水平线
                            ctx.lineTo(points[j].x, points[j].y);   // 垂直线
                        }
                        break;
                    case EAreaChart.LineStyle.Smooth:
                    default:
                        // 平滑曲线 - 使用相同的Catmull-Rom算法
                        if (points.length > 2) {
                            // 第一段：从第一个点到第二个点
                            var cp1x_line = points[0].x + (points[1].x - points[0].x) * 0.25;
                            var cp1y_line = points[0].y;
                            var cp2x_line = points[1].x - (points[2].x - points[0].x) * 0.25;
                            var cp2y_line = points[1].y - (points[2].y - points[0].y) * 0.25;
                            ctx.bezierCurveTo(cp1x_line, cp1y_line, cp2x_line, cp2y_line, points[1].x, points[1].y);

                            // 中间段：使用Catmull-Rom样条
                            for (var k = 2; k < points.length - 1; k++) {
                                var p0_line = points[k-2];
                                var p1_line = points[k-1];
                                var p2_line = points[k];
                                var p3_line = points[k+1];

                                // Catmull-Rom控制点计算
                                var cp1x_cat_line = p1_line.x + (p2_line.x - p0_line.x) / 6;
                                var cp1y_cat_line = p1_line.y + (p2_line.y - p0_line.y) / 6;
                                var cp2x_cat_line = p2_line.x - (p3_line.x - p1_line.x) / 6;
                                var cp2y_cat_line = p2_line.y - (p3_line.y - p1_line.y) / 6;

                                ctx.bezierCurveTo(cp1x_cat_line, cp1y_cat_line, cp2x_cat_line, cp2y_cat_line, p2_line.x, p2_line.y);
                            }

                            // 最后一段：到最后一个点
                            if (points.length > 2) {
                                var lastIdx_line = points.length - 1;
                                var cp1x_last_line = points[lastIdx_line-1].x + (points[lastIdx_line].x - points[lastIdx_line-2].x) * 0.25;
                                var cp1y_last_line = points[lastIdx_line-1].y + (points[lastIdx_line].y - points[lastIdx_line-2].y) * 0.25;
                                var cp2x_last_line = points[lastIdx_line].x - (points[lastIdx_line].x - points[lastIdx_line-1].x) * 0.25;
                                var cp2y_last_line = points[lastIdx_line].y;
                                ctx.bezierCurveTo(cp1x_last_line, cp1y_last_line, cp2x_last_line, cp2y_last_line, points[lastIdx_line].x, points[lastIdx_line].y);
                            }
                        } else if (points.length === 2) {
                            // 只有两个点时，使用简单的二次曲线
                            var midX_line = (points[0].x + points[1].x) / 2;
                            var midY_line = (points[0].y + points[1].y) / 2;
                            ctx.quadraticCurveTo(midX_line, points[0].y, points[1].x, points[1].y);
                        } else if (points.length === 1) {
                            // 只有一个点时，不需要绘制线条
                        } else {
                            // 多个点时，直接连线
                            for (var l = 1; l < points.length; l++) {
                                ctx.lineTo(points[l].x, points[l].y);
                            }
                        }
                        break;
                }
            }

            onPaint: {
                var ctx = getContext("2d");
                ctx.clearRect(0, 0, width, height);

                var series = root.effectiveDataSeries;
                if (series.length === 0 || series[0].data.length === 0) return;

                // 确定要显示的数据范围
                var startIndex = 0;
                var endIndex = series[0].data.length;

                if (root.maxVisiblePoints > 0) {
                    startIndex = Math.max(0, root.scrollOffset);
                    endIndex = Math.min(series[0].data.length, startIndex + root.maxVisiblePoints);
                    // 确保长度不超过maxVisiblePoints, 处理边界
                    if (endIndex - startIndex < root.maxVisiblePoints && startIndex > 0) {
                        startIndex = Math.max(0, endIndex - root.maxVisiblePoints);
                    }
                }

                var renderCount = endIndex - startIndex;
                if (renderCount <= 0) return;

                // 计算步长和基准
                var stepX = width / renderCount;
                var chartHeight = height - 16;

                // 为每个数据系列绘制图表
                for (var seriesIndex = 0; seriesIndex < series.length; seriesIndex++) {
                    var currentSeries = series[seriesIndex];
                    var data = currentSeries.data;

                    // 创建路径点
                    var points = [];
                    for (var i = 0; i < renderCount; i++) {
                        var dataIndex = startIndex + i;
                        if (dataIndex >= data.length) break;

                        var x = stepX * i + stepX / 2;
                        var y = 8 + chartHeight - (data[dataIndex].value / root.maxValue) * chartHeight;
                        points.push({x: x, y: y});
                    }

                    if (points.length === 0) continue;

                    // 绘制区域填充
                    ctx.beginPath();
                    ctx.moveTo(points[0].x, 8 + chartHeight);
                    ctx.lineTo(points[0].x, points[0].y);

                    drawAreaPath(ctx, points, root.lineStyle);

                    ctx.lineTo(points[points.length-1].x, 8 + chartHeight);
                    ctx.closePath();

                    var seriesColor = currentSeries.color;
                    var color = Qt.color(seriesColor);
                    ctx.fillStyle = Qt.rgba(color.r, color.g, color.b, 0.3);
                    ctx.fill();

                    // 绘制边界线
                    ctx.beginPath();
                    ctx.moveTo(points[0].x, points[0].y);

                    drawLinePath(ctx, points, root.lineStyle);

                    ctx.strokeStyle = seriesColor;
                    ctx.lineWidth = 2;
                    ctx.stroke();

                    // 绘制数据点 - 修正悬停点逻辑
                    // 需要将 hoveredIndex 映射到当前视图索引
                    var viewIndex = root.hoveredIndex - startIndex;
                    if (root.hoveredIndex >= startIndex && root.hoveredIndex < endIndex && viewIndex >= 0 && viewIndex < points.length) {
                        var hoveredPoint = points[viewIndex];

                        ctx.beginPath();
                        ctx.arc(hoveredPoint.x, hoveredPoint.y, 5, 0, 2 * Math.PI);
                        ctx.fillStyle = seriesColor;
                        ctx.fill();

                        ctx.beginPath();
                        ctx.arc(hoveredPoint.x, hoveredPoint.y, 3, 0, 2 * Math.PI);
                        ctx.fillStyle = "white";
                        ctx.fill();
                    }
                }
            }

            // 当数据改变时重新绘制
            Connections {
                target: root
                function onDataPointsChanged() { chartCanvas.requestPaint(); }
                function onDataSeriesChanged() { chartCanvas.requestPaint(); }
                function onAreaColorChanged() { chartCanvas.requestPaint(); }
                function onLineColorChanged() { chartCanvas.requestPaint(); }
                function onHoveredIndexChanged() { chartCanvas.requestPaint(); }
                // 添加缩放滚动重绘触发
                function onScrollOffsetChanged() { chartCanvas.requestPaint(); }
                function onMaxVisiblePointsChanged() { chartCanvas.requestPaint(); }
            }
        }

        // === 交互层 ===
        MouseArea {
            id: hoverMouseArea
            anchors.fill: parent
            hoverEnabled: true

            Timer {
                id: hideTimer
                interval: 200
                repeat: false
                onTriggered: {
                    root.hoveredIndex = -1;
                }
            }

            onPositionChanged: function(mouse) {
                hideTimer.stop();

                var series = root.effectiveDataSeries;
                if (series.length === 0 || series[0].data.length === 0) return;

                // 计算当前可视范围的数据量
                var totalCount = series[0].data.length;
                var renderCount = totalCount;
                var startIndex = 0;

                if (root.maxVisiblePoints > 0) {
                    startIndex = Math.max(0, root.scrollOffset);
                    var endIndex = Math.min(totalCount, startIndex + root.maxVisiblePoints);
                    if (endIndex - startIndex < root.maxVisiblePoints && startIndex > 0) {
                        startIndex = Math.max(0, endIndex - root.maxVisiblePoints);
                    }
                    renderCount = endIndex - startIndex;
                }

                if (renderCount <= 0) return;

                // 计算索引
                var stepX = chartCanvas.width / renderCount;
                var viewIndex = Math.floor(mouse.x / stepX);
                viewIndex = Math.max(0, Math.min(viewIndex, renderCount - 1));

                // 转换为实际数据索引
                var realIndex = startIndex + viewIndex;
                if (realIndex >= totalCount) realIndex = totalCount - 1;

                // 计算目标位置
                var baseX = root.chartPadding + viewIndex * stepX + stepX / 2;
                var targetX = Math.max(10, Math.min(baseX - tooltip.width/2, root.width - tooltip.width - 10));

                var dataValue = series[0].data[realIndex].value;
                var dataY = root.topPadding + root.chartHeight - (dataValue / root.maxValue) * root.chartHeight;
                var targetY = Math.max(10, dataY - tooltip.height - 10);

                // 更新位置
                if (root.hoveredIndex === -1) {
                    tooltip.x = targetX;
                    tooltip.y = targetY;
                } else {
                    tooltip.x = targetX;
                    tooltip.y = targetY;
                }

                if (realIndex !== root.hoveredIndex) {
                    root.hoveredIndex = realIndex;
                    root.pointHovered(realIndex, series[0].data[realIndex]);
                }
            }

            onExited: {
                hideTimer.start();
            }

            // 添加滚轮支持
            onWheel: function(wheel) {
                if (!root.zoomEnabled && !root.scrollEnabled) return;

                // 横向滚动或Shift+滚轮进行平移
                if (root.scrollEnabled && (wheel.angleDelta.x !== 0 || (wheel.modifiers & Qt.ShiftModifier))) {
                    var delta = wheel.angleDelta.x !== 0 ? wheel.angleDelta.x : wheel.angleDelta.y;
                    var scrollStep = delta > 0 ? -1 : 1;

                    var newOffset = root.scrollOffset + scrollStep;
                    var maxOffset = 0;
                    if (root.maxVisiblePoints > 0) {
                         var total = (root.effectiveDataSeries.length > 0) ? root.effectiveDataSeries[0].data.length : 0;
                         maxOffset = Math.max(0, total - root.maxVisiblePoints);
                    }

                    root.scrollOffset = Math.max(0, Math.min(newOffset, maxOffset));
                    // 用户手动滚动后暂时禁用自动滚动，直到滚动到最右边
                    root.autoScroll = (root.scrollOffset >= maxOffset);
                }
                // 纵向滚轮进行缩放 (改变显示点数)
                else if (root.zoomEnabled) {
                     var zoomStep = wheel.angleDelta.y > 0 ? -1 : 1;
                     var newMaxPoints = root.maxVisiblePoints + zoomStep;

                     // 限制最小显示点数和最大显示点数
                     if (newMaxPoints < 2) newMaxPoints = 2;
                     var totalPoints = (root.effectiveDataSeries.length > 0) ? root.effectiveDataSeries[0].data.length : 0;
                     if (totalPoints > 0 && newMaxPoints > totalPoints) newMaxPoints = totalPoints;

                     // 如果原来是0(全显示)，现在设为总数
                     if (root.maxVisiblePoints === 0 && zoomStep > 0) {
                         root.maxVisiblePoints = Math.max(2, totalPoints - 1);
                     } else if (root.maxVisiblePoints > 0) {
                         root.maxVisiblePoints = newMaxPoints;
                     }

                     // 调整Offset确保视图合理
                     if (root.maxVisiblePoints > 0) {
                         var maxOff = Math.max(0, totalPoints - root.maxVisiblePoints);
                         root.scrollOffset = Math.min(root.scrollOffset, maxOff);
                     }
                }
            }
        }
    }

    // === X轴标签 ===
    property int maxXLabels: 6
    property bool xLabelsVisible: false

    // === X轴标签 ===
    Row {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: root.chartPadding
        anchors.bottomMargin: legend.visible ? 75 : 15

        // 计算X轴标签的模型，仅显示可视区域内的标签
        property var visibleData: {
             if(!root.xLabelsVisible) return [];
             var series = root.effectiveDataSeries;
             if (series.length === 0 || series[0].data.length === 0) return [];

             var startIndex = 0;
             var totalCount = series[0].data.length;
             var renderCount = totalCount;

             if (root.maxVisiblePoints > 0) {
                  startIndex = Math.max(0, root.scrollOffset);
                  var endIndex = Math.min(totalCount, startIndex + root.maxVisiblePoints);
                  if (endIndex - startIndex < root.maxVisiblePoints && startIndex > 0) {
                        startIndex = Math.max(0, endIndex - root.maxVisiblePoints);
                  }
                  renderCount = endIndex - startIndex;
             }

             var result = [];
             for (var i = 0; i < renderCount; i++) {
                 var idx = startIndex + i;
                 if (idx < series[0].data.length) {
                     result.push(series[0].data[idx]);
                 }
             }
             return result;
        }

        Repeater {
            id: xLabelsRepeater
            model: parent.visibleData
            delegate: Item {
                // 使用 Item 包装 Text，保持占位空间，确保对齐
                width: root.chartWidth / (xLabelsRepeater.count > 0 ? xLabelsRepeater.count : 1)
                height: labelText.height

                // 计算是否显示当前标签
                property int totalCount: xLabelsRepeater.count
                // 仅根据总数和最大允许数计算步长，确保均匀分布
                property int step: Math.max(1, Math.ceil(totalCount / root.maxXLabels))
                property bool shouldShow: index % step === 0

                Text {
                    id: labelText
                    anchors.centerIn: parent
                    text: modelData.month
                    font.pixelSize: root.fontSize - 2
                    color: root.subtitleColor
                    horizontalAlignment: Text.AlignHCenter
                    visible: parent.shouldShow
                }
            }
        }
    }

    // === 悬停提示框 ===
    Rectangle {
        id: tooltip
        // 使用 opacity 控制显示隐藏，配合 Behavior
        opacity: root.hoveredIndex >= 0 ? 1 : 0
        visible: opacity > 0

        width: tooltipContent.width + 20
        height: tooltipContent.height + 16
        radius: 8
        color: root.tooltipColor
        border.color: root.lineColor
        border.width: 1

        // 动态定位 - 现在由 MouseArea 控制
        x: 0
        y: 0

        // 添加平滑移动动画
        Behavior on x {
            enabled: root.hoveredIndex >= 0
            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
        }
        Behavior on y {
            enabled: root.hoveredIndex >= 0
            NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Column {
            id: tooltipContent
            anchors.centerIn: parent
            spacing: 4

            Text {
                text: root.hoveredIndex >= 0 && root.effectiveDataSeries.length > 0 ? root.effectiveDataSeries[0].data[root.hoveredIndex].label : ""
                font.pixelSize: root.fontSize - 1
                color: root.tooltipTextColor
                font.bold: true
                anchors.horizontalCenter: parent.horizontalCenter
            }

            // 显示所有数据系列的值
            Repeater {
                model: root.effectiveDataSeries

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    spacing: 5

                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: modelData.color
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: modelData.name
                        font.pixelSize: root.fontSize - 2
                        color: root.subtitleColor
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: root.hoveredIndex >= 0 && modelData.data.length > root.hoveredIndex ? modelData.data[root.hoveredIndex].value : ""
                        font.pixelSize: root.fontSize - 1
                        color: root.tooltipTextColor
                        font.bold: true
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

    }

    // === 底部图例 ===
    Row {
        id: legend
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: 20
        spacing: 30
        visible: root.effectiveDataSeries.length > 1 || (root.effectiveDataSeries.length === 1 && root.effectiveDataSeries[0].name !== "Data")

        Repeater {
            model: root.effectiveDataSeries

            Row {
                spacing: 8

                Rectangle {
                    width: 12
                    height: 12
                    radius: 2
                    color: modelData.color
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: modelData.name
                    font.pixelSize: root.fontSize - 2
                    color: root.subtitleColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }

    // 监听线条样式变化
    Connections {
        target: root
        function onLineStyleChanged() {
            chartCanvas.requestPaint();
        }
    }
}
