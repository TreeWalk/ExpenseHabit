import Foundation
import SwiftData

enum ExpenseHabitSchemaV1: VersionedSchema {
    static var versionIdentifier = Schema.Version(1, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Skill.self, HardAsset.self, SoftAsset.self, EnjoymentLog.self, BudgetSettings.self, WidgetConfig.self]
    }

    @Model
    final class Skill {
        var title: String
        var emoji: String
        var valueIndex: Int
        var createdAt: Date

        var hardAssets: [HardAsset]
        var softAssets: [SoftAsset]
        var enjoymentHistory: [EnjoymentLog]

        var isSessionActive: Bool
        var sessionStartDate: Date?
        var isPaused: Bool
        var pausedElapsed: TimeInterval

        init(
            title: String,
            emoji: String,
            valueIndex: Int,
            createdAt: Date,
            isSessionActive: Bool,
            sessionStartDate: Date?,
            isPaused: Bool,
            pausedElapsed: TimeInterval
        ) {
            self.title = title
            self.emoji = emoji
            self.valueIndex = valueIndex
            self.createdAt = createdAt
            self.hardAssets = []
            self.softAssets = []
            self.enjoymentHistory = []
            self.isSessionActive = isSessionActive
            self.sessionStartDate = sessionStartDate
            self.isPaused = isPaused
            self.pausedElapsed = pausedElapsed
        }
    }

    @Model
    final class HardAsset {
        var name: String
        var cost: Double
        var purchaseDate: Date
        var skill: Skill?

        init(name: String, cost: Double, purchaseDate: Date) {
            self.name = name
            self.cost = cost
            self.purchaseDate = purchaseDate
            self.skill = nil
        }
    }

    @Model
    final class SoftAsset {
        var title: String
        var duration: TimeInterval
        var date: Date
        var skill: Skill?

        init(title: String, duration: TimeInterval, date: Date) {
            self.title = title
            self.duration = duration
            self.date = date
            self.skill = nil
        }
    }

    @Model
    final class EnjoymentLog {
        var date: Date
        var score: Int
        var note: String?
        var skill: Skill?

        init(date: Date, score: Int, note: String?) {
            self.date = date
            self.score = score
            self.note = note
            self.skill = nil
        }
    }

    @Model
    final class BudgetSettings {
        var monthlyBudget: Double
        var currentMonthSpent: Double
        var lastResetMonth: Int
        var lastResetYear: Int

        init(monthlyBudget: Double, currentMonthSpent: Double, lastResetMonth: Int, lastResetYear: Int) {
            self.monthlyBudget = monthlyBudget
            self.currentMonthSpent = currentMonthSpent
            self.lastResetMonth = lastResetMonth
            self.lastResetYear = lastResetYear
        }
    }

    @Model
    final class WidgetConfig {
        var widgetTypeRaw: String
        var sizeRaw: String
        var position: Int
        var isVisible: Bool
        var boundSkillTitle: String?

        init(widgetTypeRaw: String, sizeRaw: String, position: Int, isVisible: Bool, boundSkillTitle: String?) {
            self.widgetTypeRaw = widgetTypeRaw
            self.sizeRaw = sizeRaw
            self.position = position
            self.isVisible = isVisible
            self.boundSkillTitle = boundSkillTitle
        }
    }
}

enum ExpenseHabitSchemaV2: VersionedSchema {
    static var versionIdentifier = Schema.Version(2, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Hobby.self, HardAsset.self, SoftAsset.self, EnjoymentLog.self, BudgetSettings.self, WidgetConfig.self]
    }

    @Model
    final class Hobby {
        var title: String
        var emoji: String
        var valueIndex: Int
        var createdAt: Date

        var hardAssets: [HardAsset]

        var softAssets: [SoftAsset]

        var enjoymentHistory: [EnjoymentLog]

        var isSessionActive: Bool
        var sessionStartDate: Date?
        var isPaused: Bool
        var pausedElapsed: TimeInterval

        init(
            title: String,
            emoji: String,
            valueIndex: Int,
            createdAt: Date,
            isSessionActive: Bool,
            sessionStartDate: Date?,
            isPaused: Bool,
            pausedElapsed: TimeInterval
        ) {
            self.title = title
            self.emoji = emoji
            self.valueIndex = valueIndex
            self.createdAt = createdAt
            self.hardAssets = []
            self.softAssets = []
            self.enjoymentHistory = []
            self.isSessionActive = isSessionActive
            self.sessionStartDate = sessionStartDate
            self.isPaused = isPaused
            self.pausedElapsed = pausedElapsed
        }
    }

    @Model
    final class HardAsset {
        var name: String
        var cost: Double
        var purchaseDate: Date
        var skill: Hobby?

        init(name: String, cost: Double, purchaseDate: Date) {
            self.name = name
            self.cost = cost
            self.purchaseDate = purchaseDate
            self.skill = nil
        }
    }

    @Model
    final class SoftAsset {
        var title: String
        var duration: TimeInterval
        var date: Date
        var skill: Hobby?

        init(title: String, duration: TimeInterval, date: Date) {
            self.title = title
            self.duration = duration
            self.date = date
            self.skill = nil
        }
    }

    @Model
    final class EnjoymentLog {
        var date: Date
        var score: Int
        var note: String?

        var skill: Hobby?

        init(date: Date, score: Int, note: String?) {
            self.date = date
            self.score = score
            self.note = note
            self.skill = nil
        }
    }

    @Model
    final class BudgetSettings {
        var monthlyBudget: Double
        var currentMonthSpent: Double
        var lastResetMonth: Int
        var lastResetYear: Int

        init(monthlyBudget: Double, currentMonthSpent: Double, lastResetMonth: Int, lastResetYear: Int) {
            self.monthlyBudget = monthlyBudget
            self.currentMonthSpent = currentMonthSpent
            self.lastResetMonth = lastResetMonth
            self.lastResetYear = lastResetYear
        }
    }

    @Model
    final class WidgetConfig {
        var widgetTypeRaw: String
        var sizeRaw: String
        var position: Int
        var isVisible: Bool
        var boundSkillTitle: String?

        init(widgetTypeRaw: String, sizeRaw: String, position: Int, isVisible: Bool, boundSkillTitle: String?) {
            self.widgetTypeRaw = widgetTypeRaw
            self.sizeRaw = sizeRaw
            self.position = position
            self.isVisible = isVisible
            self.boundSkillTitle = boundSkillTitle
        }
    }
}

enum ExpenseHabitSchemaV3: VersionedSchema {
    static var versionIdentifier = Schema.Version(3, 0, 0)

    static var models: [any PersistentModel.Type] {
        [Hobby.self, HardAsset.self, SoftAsset.self, EnjoymentLog.self, BudgetSettings.self, WidgetConfig.self]
    }
}

enum ExpenseHabitMigrationPlan: SchemaMigrationPlan {
    static var schemas: [any VersionedSchema.Type] {
        [ExpenseHabitSchemaV1.self, ExpenseHabitSchemaV2.self, ExpenseHabitSchemaV3.self]
    }

    static var stages: [MigrationStage] {
        [migrateV1toV2, migrateV2toV3]
    }

    private struct LegacyHardAssetSnapshot {
        let name: String
        let cost: Double
        let purchaseDate: Date
    }

    private struct LegacySoftAssetSnapshot {
        let title: String
        let duration: TimeInterval
        let date: Date
    }

    private struct LegacyEnjoymentLogSnapshot {
        let date: Date
        let score: Int
        let note: String?
    }

    private struct LegacySkillSnapshot {
        let title: String
        let emoji: String
        let valueIndex: Int
        let createdAt: Date
        let isSessionActive: Bool
        let sessionStartDate: Date?
        let isPaused: Bool
        let pausedElapsed: TimeInterval
        let hardAssets: [LegacyHardAssetSnapshot]
        let softAssets: [LegacySoftAssetSnapshot]
        let enjoymentLogs: [LegacyEnjoymentLogSnapshot]
    }

    private struct LegacyBudgetSnapshot {
        let monthlyBudget: Double
        let currentMonthSpent: Double
        let lastResetMonth: Int
        let lastResetYear: Int
    }

    private struct LegacyWidgetSnapshot {
        let widgetTypeRaw: String
        let sizeRaw: String
        let position: Int
        let isVisible: Bool
        let boundSkillTitle: String?
    }

    private struct LegacySnapshot {
        let skills: [LegacySkillSnapshot]
        let budgets: [LegacyBudgetSnapshot]
        let widgets: [LegacyWidgetSnapshot]
    }

    private static var cachedLegacySnapshot: LegacySnapshot?

    private static let migrateV1toV2 = MigrationStage.custom(
        fromVersion: ExpenseHabitSchemaV1.self,
        toVersion: ExpenseHabitSchemaV2.self,
        willMigrate: { context in
            let legacySkills = try context.fetch(FetchDescriptor<ExpenseHabitSchemaV1.Skill>())
            let legacyBudgets = try context.fetch(FetchDescriptor<ExpenseHabitSchemaV1.BudgetSettings>())
            let legacyWidgets = try context.fetch(FetchDescriptor<ExpenseHabitSchemaV1.WidgetConfig>())

            let skillSnapshots = legacySkills.map { skill in
                LegacySkillSnapshot(
                    title: skill.title,
                    emoji: skill.emoji,
                    valueIndex: skill.valueIndex,
                    createdAt: skill.createdAt,
                    isSessionActive: skill.isSessionActive,
                    sessionStartDate: skill.sessionStartDate,
                    isPaused: skill.isPaused,
                    pausedElapsed: skill.pausedElapsed,
                    hardAssets: skill.hardAssets.map {
                        LegacyHardAssetSnapshot(name: $0.name, cost: $0.cost, purchaseDate: $0.purchaseDate)
                    },
                    softAssets: skill.softAssets.map {
                        LegacySoftAssetSnapshot(title: $0.title, duration: $0.duration, date: $0.date)
                    },
                    enjoymentLogs: skill.enjoymentHistory.map {
                        LegacyEnjoymentLogSnapshot(date: $0.date, score: $0.score, note: $0.note)
                    }
                )
            }

            let budgetSnapshots = legacyBudgets.map {
                LegacyBudgetSnapshot(
                    monthlyBudget: $0.monthlyBudget,
                    currentMonthSpent: $0.currentMonthSpent,
                    lastResetMonth: $0.lastResetMonth,
                    lastResetYear: $0.lastResetYear
                )
            }

            let widgetSnapshots = legacyWidgets.map {
                LegacyWidgetSnapshot(
                    widgetTypeRaw: $0.widgetTypeRaw,
                    sizeRaw: $0.sizeRaw,
                    position: $0.position,
                    isVisible: $0.isVisible,
                    boundSkillTitle: $0.boundSkillTitle
                )
            }

            cachedLegacySnapshot = LegacySnapshot(
                skills: skillSnapshots,
                budgets: budgetSnapshots,
                widgets: widgetSnapshots
            )
        },
        didMigrate: { context in
            guard let snapshot = cachedLegacySnapshot else { return }
            defer { cachedLegacySnapshot = nil }

            let existingHobbies = try context.fetch(FetchDescriptor<ExpenseHabitSchemaV2.Hobby>())
            if !existingHobbies.isEmpty { return }

            for budget in snapshot.budgets {
                let newBudget = ExpenseHabitSchemaV2.BudgetSettings(
                    monthlyBudget: budget.monthlyBudget,
                    currentMonthSpent: budget.currentMonthSpent,
                    lastResetMonth: budget.lastResetMonth,
                    lastResetYear: budget.lastResetYear
                )
                context.insert(newBudget)
            }

            for widget in snapshot.widgets {
                let newWidget = ExpenseHabitSchemaV2.WidgetConfig(
                    widgetTypeRaw: widget.widgetTypeRaw,
                    sizeRaw: widget.sizeRaw,
                    position: widget.position,
                    isVisible: widget.isVisible,
                    boundSkillTitle: widget.boundSkillTitle
                )
                context.insert(newWidget)
            }

            for skill in snapshot.skills {
                let hobby = ExpenseHabitSchemaV2.Hobby(
                    title: skill.title,
                    emoji: skill.emoji,
                    valueIndex: skill.valueIndex,
                    createdAt: skill.createdAt,
                    isSessionActive: skill.isSessionActive,
                    sessionStartDate: skill.sessionStartDate,
                    isPaused: skill.isPaused,
                    pausedElapsed: skill.pausedElapsed
                )
                context.insert(hobby)

                for hard in skill.hardAssets {
                    let newHardAsset = ExpenseHabitSchemaV2.HardAsset(
                        name: hard.name,
                        cost: hard.cost,
                        purchaseDate: hard.purchaseDate
                    )
                    newHardAsset.skill = hobby
                    context.insert(newHardAsset)
                }

                for soft in skill.softAssets {
                    let newSoftAsset = ExpenseHabitSchemaV2.SoftAsset(
                        title: soft.title,
                        duration: soft.duration,
                        date: soft.date
                    )
                    newSoftAsset.skill = hobby
                    context.insert(newSoftAsset)
                }

                for log in skill.enjoymentLogs {
                    let newLog = ExpenseHabitSchemaV2.EnjoymentLog(
                        date: log.date,
                        score: log.score,
                        note: log.note
                    )
                    newLog.skill = hobby
                    context.insert(newLog)
                }
            }

            try context.save()
        }
    )

    private static let migrateV2toV3 = MigrationStage.lightweight(
        fromVersion: ExpenseHabitSchemaV2.self,
        toVersion: ExpenseHabitSchemaV3.self
    )
}
