import SwiftUI

struct LiveSessionView: View {

    @ObservedObject private var bleManager = SparbarBLEManager.shared

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 18) {
                Text("LIVE SESSION")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)

                HStack(spacing: 14) {
                    StatCard(title: "PUNCHES", value: "\(bleManager.punchCount)")
                    StatCard(title: "POWER", value: String(format: "%.2f", bleManager.lastPower))
                    StatCard(title: "SPEED", value: String(format: "%.2f", bleManager.lastSpeed))
                }

                HStack(spacing: 14) {
                    StatCard(title: "LEFT", value: "\(bleManager.leftCount)")
                    StatCard(title: "RIGHT", value: "\(bleManager.rightCount)")
                    StatCard(title: "TYPE", value: "\(bleManager.lastType)")
                }

                HStack(spacing: 14) {
                    StatCard(title: "JABS", value: "\(bleManager.jabCount)")
                    StatCard(title: "HOOKS", value: "\(bleManager.hookCount)")
                    StatCard(title: "POWER", value: "\(bleManager.powerPunchCount)")
                }

                Spacer()

                Text(bleManager.isConnected ? "Sensors Connected" : "Waiting for sensors…")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.white.opacity(0.75))
                    .padding(.bottom, 10)
            }
            .padding(.top, 20)
            .padding(.horizontal, 18)
        }
    }
}

private struct StatCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.white.opacity(0.6))
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .background(Color.white.opacity(0.06))
        .cornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.white.opacity(0.12), lineWidth: 1)
        )
    }
}
