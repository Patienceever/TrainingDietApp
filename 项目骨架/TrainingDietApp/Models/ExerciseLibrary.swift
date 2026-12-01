//
//  ExerciseLibrary.swift
//  内置动作库：种子数据 + 首次启动播种 + 分类常量。
//  动作「名称/肌群/器械」对照参考 GitHub 公开数据集：
//   - yuhonas/free-exercise-db（800+ 动作，muscle group + equipment + instructions）
//   - hasaneyldrm/exercises-dataset（1,324 动作，bodyPart + equipment + 10 语说明）
//  本文件人工整理为中文常用动作，覆盖健身房主流动作；缺口由「自定义动作」补齐。
//

import Foundation
import SwiftData

/// 动作库种子条目（播种后转为 Exercise 模型，isCustom = false）
struct ExerciseSeed {
    let name: String
    let muscleGroup: String
    let equipment: String
}

enum ExerciseLibrary {

    /// 首次启动：Exercise 表为空时，把内置动作库播种进去（幂等，非空则跳过）。
    static func seedIfNeeded(context: ModelContext) {
        let count = (try? context.fetchCount(FetchDescriptor<Exercise>())) ?? 0
        guard count == 0 else { return }
        for seed in seeds {
            context.insert(Exercise(name: seed.name,
                                    muscleGroup: seed.muscleGroup,
                                    equipment: seed.equipment,
                                    isCustom: false))
        }
        try? context.save()
    }

    // MARK: - 内置动作库（胸 / 背 / 肩 / 二头 / 三头 / 腿 / 臀 / 小腿 / 核心 / 前臂 / 全身 / 有氧 / 其他）

    static let seeds: [ExerciseSeed] = [
        // MARK: 胸
        ExerciseSeed(name: "杠铃卧推", muscleGroup: "胸", equipment: "杠铃"),
        ExerciseSeed(name: "上斜杠铃卧推", muscleGroup: "胸", equipment: "杠铃"),
        ExerciseSeed(name: "下斜杠铃卧推", muscleGroup: "胸", equipment: "杠铃"),
        ExerciseSeed(name: "地板卧推", muscleGroup: "胸", equipment: "杠铃"),
        ExerciseSeed(name: "史密斯卧推", muscleGroup: "胸", equipment: "器械"),
        ExerciseSeed(name: "哑铃卧推", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "上斜哑铃卧推", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "下斜哑铃卧推", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "哑铃飞鸟", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "上斜哑铃飞鸟", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "下斜哑铃飞鸟", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "哑铃仰卧屈臂上拉", muscleGroup: "胸", equipment: "哑铃"),
        ExerciseSeed(name: "坐姿推胸", muscleGroup: "胸", equipment: "器械"),
        ExerciseSeed(name: "蝴蝶机夹胸", muscleGroup: "胸", equipment: "器械"),
        ExerciseSeed(name: "器械飞鸟", muscleGroup: "胸", equipment: "器械"),
        ExerciseSeed(name: "绳索夹胸", muscleGroup: "胸", equipment: "绳索"),
        ExerciseSeed(name: "上斜绳索夹胸", muscleGroup: "胸", equipment: "绳索"),
        ExerciseSeed(name: "下斜绳索夹胸", muscleGroup: "胸", equipment: "绳索"),
        ExerciseSeed(name: "单臂绳索夹胸", muscleGroup: "胸", equipment: "绳索"),
        ExerciseSeed(name: "俯卧撑", muscleGroup: "胸", equipment: "自重"),
        ExerciseSeed(name: "宽距俯卧撑", muscleGroup: "胸", equipment: "自重"),
        ExerciseSeed(name: "钻石俯卧撑", muscleGroup: "胸", equipment: "自重"),
        ExerciseSeed(name: "上斜俯卧撑", muscleGroup: "胸", equipment: "自重"),
        ExerciseSeed(name: "下斜俯卧撑", muscleGroup: "胸", equipment: "自重"),
        ExerciseSeed(name: "双杠臂屈伸", muscleGroup: "胸", equipment: "自重"),
        ExerciseSeed(name: "药球俯卧撑", muscleGroup: "胸", equipment: "药球"),
        ExerciseSeed(name: "弹力带夹胸", muscleGroup: "胸", equipment: "弹力带"),
        ExerciseSeed(name: "弹力带俯卧撑", muscleGroup: "胸", equipment: "弹力带"),

        // MARK: 背
        ExerciseSeed(name: "杠铃划船", muscleGroup: "背", equipment: "杠铃"),
        ExerciseSeed(name: "潘德勒划船", muscleGroup: "背", equipment: "杠铃"),
        ExerciseSeed(name: "T杠划船", muscleGroup: "背", equipment: "杠铃"),
        ExerciseSeed(name: "史密斯划船", muscleGroup: "背", equipment: "器械"),
        ExerciseSeed(name: "单臂哑铃划船", muscleGroup: "背", equipment: "哑铃"),
        ExerciseSeed(name: "双臂哑铃划船", muscleGroup: "背", equipment: "哑铃"),
        ExerciseSeed(name: "杠铃耸肩", muscleGroup: "背", equipment: "杠铃"),
        ExerciseSeed(name: "哑铃耸肩", muscleGroup: "背", equipment: "哑铃"),
        ExerciseSeed(name: "高位下拉", muscleGroup: "背", equipment: "器械"),
        ExerciseSeed(name: "坐姿划船", muscleGroup: "背", equipment: "器械"),
        ExerciseSeed(name: "直臂下拉", muscleGroup: "背", equipment: "器械"),
        ExerciseSeed(name: "辅助引体向上", muscleGroup: "背", equipment: "器械"),
        ExerciseSeed(name: "坐姿绳索划船", muscleGroup: "背", equipment: "绳索"),
        ExerciseSeed(name: "单臂绳索划船", muscleGroup: "背", equipment: "绳索"),
        ExerciseSeed(name: "绳索直臂下拉", muscleGroup: "背", equipment: "绳索"),
        ExerciseSeed(name: "引体向上", muscleGroup: "背", equipment: "自重"),
        ExerciseSeed(name: "宽握引体向上", muscleGroup: "背", equipment: "自重"),
        ExerciseSeed(name: "反握引体向上", muscleGroup: "背", equipment: "自重"),
        ExerciseSeed(name: "窄握引体向上", muscleGroup: "背", equipment: "自重"),
        ExerciseSeed(name: "澳式划船", muscleGroup: "背", equipment: "自重"),
        ExerciseSeed(name: "山羊挺身", muscleGroup: "背", equipment: "自重"),

        // MARK: 肩
        ExerciseSeed(name: "站姿杠铃推举", muscleGroup: "肩", equipment: "杠铃"),
        ExerciseSeed(name: "坐姿杠铃推举", muscleGroup: "肩", equipment: "杠铃"),
        ExerciseSeed(name: "杠铃直立划船", muscleGroup: "肩", equipment: "杠铃"),
        ExerciseSeed(name: "借力推举", muscleGroup: "肩", equipment: "杠铃"),
        ExerciseSeed(name: "坐姿哑铃推举", muscleGroup: "肩", equipment: "哑铃"),
        ExerciseSeed(name: "站姿哑铃推举", muscleGroup: "肩", equipment: "哑铃"),
        ExerciseSeed(name: "阿诺德推举", muscleGroup: "肩", equipment: "哑铃"),
        ExerciseSeed(name: "哑铃前平举", muscleGroup: "肩", equipment: "哑铃"),
        ExerciseSeed(name: "哑铃侧平举", muscleGroup: "肩", equipment: "哑铃"),
        ExerciseSeed(name: "俯身哑铃飞鸟", muscleGroup: "肩", equipment: "哑铃"),
        ExerciseSeed(name: "器械推举", muscleGroup: "肩", equipment: "器械"),
        ExerciseSeed(name: "蝴蝶机反向飞鸟", muscleGroup: "肩", equipment: "器械"),
        ExerciseSeed(name: "绳索侧平举", muscleGroup: "肩", equipment: "绳索"),
        ExerciseSeed(name: "绳索前平举", muscleGroup: "肩", equipment: "绳索"),
        ExerciseSeed(name: "绳索面拉", muscleGroup: "肩", equipment: "绳索"),
        ExerciseSeed(name: "壶铃推举", muscleGroup: "肩", equipment: "壶铃"),
        ExerciseSeed(name: "弹力带侧平举", muscleGroup: "肩", equipment: "弹力带"),
        ExerciseSeed(name: "弹力带面拉", muscleGroup: "肩", equipment: "弹力带"),
        ExerciseSeed(name: "倒立撑", muscleGroup: "肩", equipment: "自重"),
        ExerciseSeed(name: "派克俯卧撑", muscleGroup: "肩", equipment: "自重"),

        // MARK: 二头
        ExerciseSeed(name: "杠铃弯举", muscleGroup: "二头", equipment: "杠铃"),
        ExerciseSeed(name: "EZ杠弯举", muscleGroup: "二头", equipment: "杠铃"),
        ExerciseSeed(name: "反握杠铃弯举", muscleGroup: "二头", equipment: "杠铃"),
        ExerciseSeed(name: "哑铃弯举", muscleGroup: "二头", equipment: "哑铃"),
        ExerciseSeed(name: "交替哑铃弯举", muscleGroup: "二头", equipment: "哑铃"),
        ExerciseSeed(name: "锤式弯举", muscleGroup: "二头", equipment: "哑铃"),
        ExerciseSeed(name: "上斜哑铃弯举", muscleGroup: "二头", equipment: "哑铃"),
        ExerciseSeed(name: "集中弯举", muscleGroup: "二头", equipment: "哑铃"),
        ExerciseSeed(name: "牧师凳弯举", muscleGroup: "二头", equipment: "器械"),
        ExerciseSeed(name: "器械弯举", muscleGroup: "二头", equipment: "器械"),
        ExerciseSeed(name: "绳索弯举", muscleGroup: "二头", equipment: "绳索"),
        ExerciseSeed(name: "单臂绳索弯举", muscleGroup: "二头", equipment: "绳索"),
        ExerciseSeed(name: "高位绳索弯举", muscleGroup: "二头", equipment: "绳索"),
        ExerciseSeed(name: "弹力带弯举", muscleGroup: "二头", equipment: "弹力带"),

        // MARK: 三头
        ExerciseSeed(name: "窄距卧推", muscleGroup: "三头", equipment: "杠铃"),
        ExerciseSeed(name: "仰卧杠铃臂屈伸", muscleGroup: "三头", equipment: "杠铃"),
        ExerciseSeed(name: "仰卧哑铃臂屈伸", muscleGroup: "三头", equipment: "哑铃"),
        ExerciseSeed(name: "哑铃颈后臂屈伸", muscleGroup: "三头", equipment: "哑铃"),
        ExerciseSeed(name: "单臂哑铃臂屈伸", muscleGroup: "三头", equipment: "哑铃"),
        ExerciseSeed(name: "俯身哑铃臂屈伸", muscleGroup: "三头", equipment: "哑铃"),
        ExerciseSeed(name: "绳索下压", muscleGroup: "三头", equipment: "绳索"),
        ExerciseSeed(name: "反握绳索下压", muscleGroup: "三头", equipment: "绳索"),
        ExerciseSeed(name: "单臂绳索下压", muscleGroup: "三头", equipment: "绳索"),
        ExerciseSeed(name: "绳索颈后臂屈伸", muscleGroup: "三头", equipment: "绳索"),
        ExerciseSeed(name: "器械臂屈伸", muscleGroup: "三头", equipment: "器械"),
        ExerciseSeed(name: "凳上臂屈伸", muscleGroup: "三头", equipment: "自重"),
        ExerciseSeed(name: "弹力带下压", muscleGroup: "三头", equipment: "弹力带"),

        // MARK: 腿（股四头 / 腘绳 / 内收，硬拉系后链复合归此）
        ExerciseSeed(name: "杠铃深蹲", muscleGroup: "腿", equipment: "杠铃"),
        ExerciseSeed(name: "前蹲", muscleGroup: "腿", equipment: "杠铃"),
        ExerciseSeed(name: "箱式深蹲", muscleGroup: "腿", equipment: "杠铃"),
        ExerciseSeed(name: "史密斯深蹲", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "高脚杯深蹲", muscleGroup: "腿", equipment: "哑铃"),
        ExerciseSeed(name: "哑铃弓步", muscleGroup: "腿", equipment: "哑铃"),
        ExerciseSeed(name: "行走弓步", muscleGroup: "腿", equipment: "哑铃"),
        ExerciseSeed(name: "保加利亚分腿蹲", muscleGroup: "腿", equipment: "哑铃"),
        ExerciseSeed(name: "上步", muscleGroup: "腿", equipment: "哑铃"),
        ExerciseSeed(name: "腿举", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "哈克深蹲", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "腿屈伸", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "腿弯举", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "坐姿腿弯举", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "内收机", muscleGroup: "腿", equipment: "器械"),
        ExerciseSeed(name: "杠铃硬拉", muscleGroup: "腿", equipment: "杠铃"),
        ExerciseSeed(name: "罗马尼亚硬拉", muscleGroup: "腿", equipment: "杠铃"),
        ExerciseSeed(name: "直腿硬拉", muscleGroup: "腿", equipment: "杠铃"),
        ExerciseSeed(name: "徒手深蹲", muscleGroup: "腿", equipment: "自重"),
        ExerciseSeed(name: "跳跃深蹲", muscleGroup: "腿", equipment: "自重"),
        ExerciseSeed(name: "单腿深蹲", muscleGroup: "腿", equipment: "自重"),
        ExerciseSeed(name: "靠墙静蹲", muscleGroup: "腿", equipment: "自重"),
        ExerciseSeed(name: "徒手弓步", muscleGroup: "腿", equipment: "自重"),
        ExerciseSeed(name: "壶铃深蹲", muscleGroup: "腿", equipment: "壶铃"),

        // MARK: 臀
        ExerciseSeed(name: "杠铃臀推", muscleGroup: "臀", equipment: "杠铃"),
        ExerciseSeed(name: "相扑硬拉", muscleGroup: "臀", equipment: "杠铃"),
        ExerciseSeed(name: "早安式体前屈", muscleGroup: "臀", equipment: "杠铃"),
        ExerciseSeed(name: "杠铃臀桥", muscleGroup: "臀", equipment: "杠铃"),
        ExerciseSeed(name: "臀桥", muscleGroup: "臀", equipment: "自重"),
        ExerciseSeed(name: "单腿臀桥", muscleGroup: "臀", equipment: "自重"),
        ExerciseSeed(name: "哑铃臀桥", muscleGroup: "臀", equipment: "哑铃"),
        ExerciseSeed(name: "绳索后踢腿", muscleGroup: "臀", equipment: "绳索"),
        ExerciseSeed(name: "绳索髋外展", muscleGroup: "臀", equipment: "绳索"),
        ExerciseSeed(name: "外展机", muscleGroup: "臀", equipment: "器械"),
        ExerciseSeed(name: "蚌式开合", muscleGroup: "臀", equipment: "自重"),
        ExerciseSeed(name: "弹力带侧向行走", muscleGroup: "臀", equipment: "弹力带"),
        ExerciseSeed(name: "壶铃摆动", muscleGroup: "臀", equipment: "壶铃"),

        // MARK: 小腿
        ExerciseSeed(name: "站姿提踵", muscleGroup: "小腿", equipment: "器械"),
        ExerciseSeed(name: "坐姿提踵", muscleGroup: "小腿", equipment: "器械"),
        ExerciseSeed(name: "驴式提踵", muscleGroup: "小腿", equipment: "器械"),
        ExerciseSeed(name: "单腿提踵", muscleGroup: "小腿", equipment: "自重"),
        ExerciseSeed(name: "哑铃提踵", muscleGroup: "小腿", equipment: "哑铃"),
        ExerciseSeed(name: "杠铃提踵", muscleGroup: "小腿", equipment: "杠铃"),

        // MARK: 核心
        ExerciseSeed(name: "卷腹", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "仰卧起坐", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "平板支撑", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "侧平板支撑", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "俄罗斯转体", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "悬垂举腿", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "仰卧举腿", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "自行车卷腹", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "登山者", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "健腹轮", muscleGroup: "核心", equipment: "器械"),
        ExerciseSeed(name: "绳索卷腹", muscleGroup: "核心", equipment: "绳索"),
        ExerciseSeed(name: "V字两头起", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "死虫式", muscleGroup: "核心", equipment: "自重"),
        ExerciseSeed(name: "药球俄罗斯转体", muscleGroup: "核心", equipment: "药球"),
        ExerciseSeed(name: "弹力带卷腹", muscleGroup: "核心", equipment: "弹力带"),

        // MARK: 前臂
        ExerciseSeed(name: "腕弯举", muscleGroup: "前臂", equipment: "哑铃"),
        ExerciseSeed(name: "反握腕弯举", muscleGroup: "前臂", equipment: "哑铃"),
        ExerciseSeed(name: "杠铃腕弯举", muscleGroup: "前臂", equipment: "杠铃"),
        ExerciseSeed(name: "农夫行走", muscleGroup: "前臂", equipment: "哑铃"),
        ExerciseSeed(name: "杠铃片捏握", muscleGroup: "前臂", equipment: "器械"),
        ExerciseSeed(name: "毛巾引体向上", muscleGroup: "前臂", equipment: "自重"),

        // MARK: 全身
        ExerciseSeed(name: "波比跳", muscleGroup: "全身", equipment: "自重"),
        ExerciseSeed(name: "土耳其起立", muscleGroup: "全身", equipment: "壶铃"),
        ExerciseSeed(name: "杠铃高翻", muscleGroup: "全身", equipment: "杠铃"),
        ExerciseSeed(name: "杠铃抓举", muscleGroup: "全身", equipment: "杠铃"),
        ExerciseSeed(name: "火箭推", muscleGroup: "全身", equipment: "哑铃"),
        ExerciseSeed(name: "壶铃高翻", muscleGroup: "全身", equipment: "壶铃"),
        ExerciseSeed(name: "战绳", muscleGroup: "全身", equipment: "其他"),
        ExerciseSeed(name: "药球砸地", muscleGroup: "全身", equipment: "药球"),

        // MARK: 有氧
        ExerciseSeed(name: "跑步", muscleGroup: "有氧", equipment: "其他"),
        ExerciseSeed(name: "快走", muscleGroup: "有氧", equipment: "其他"),
        ExerciseSeed(name: "跳绳", muscleGroup: "有氧", equipment: "其他"),
        ExerciseSeed(name: "开合跳", muscleGroup: "有氧", equipment: "自重"),
        ExerciseSeed(name: "动感单车", muscleGroup: "有氧", equipment: "器械"),
        ExerciseSeed(name: "划船机", muscleGroup: "有氧", equipment: "器械"),
        ExerciseSeed(name: "椭圆机", muscleGroup: "有氧", equipment: "器械"),
        ExerciseSeed(name: "登山机", muscleGroup: "有氧", equipment: "器械"),
        ExerciseSeed(name: "爬楼梯", muscleGroup: "有氧", equipment: "器械"),
        ExerciseSeed(name: "游泳", muscleGroup: "有氧", equipment: "其他"),

        // MARK: 其他（放松 / 拉伸）
        ExerciseSeed(name: "拉伸", muscleGroup: "其他", equipment: "其他"),
        ExerciseSeed(name: "瑜伽", muscleGroup: "其他", equipment: "其他"),
        ExerciseSeed(name: "泡沫轴放松", muscleGroup: "其他", equipment: "器械"),
    ]
}
