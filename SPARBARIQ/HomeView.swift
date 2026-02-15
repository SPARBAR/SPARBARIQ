import SwiftUI

struct HomeView: View {

    @StateObject private var bleManager = SparbarBLEManager.shared
    @State private var goToSession = false

    var body: some View {
        NavigationStack {
            ZStack {

                Image("FighterMainBG")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)

                VStack(spacing: 10) {

                    Spacer()

                    Image("sparbarLogo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 240 * 1.20)
                        .offset(y: -135)

                    Image("glowOverlay")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 260)
                        .offset(y: -135)

                    // Status
                    Text(bleManager.statusText)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.85))
                        .padding(.top, -110)

                    // Sensor badges (premium feel)
                    HStack(spacing: 10) {
                        SensorBadge(title: "LEFT", isOn: bleManager.isLeftConnected)
                        SensorBadge(title: "RIGHT", isOn: bleManager.isRightConnected)
                    }
                    .padding(.top, 6)

                    Spacer()

                    Button(action: {
                        if bleManager.isConnected {
                            goToSession = true
                        }
                    }) {
                        Text("START SESSION")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(.black)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(bleManager.isConnected ? Color.yellow : Color.gray.opacity(0.6))
                            .cornerRadius(30)
                    }
                    .disabled(!bleManager.isConnected)
                    .padding(.horizontal, 40)

                    Button(action: {
                        bleManager.connectSensors()
                    }) {
                        Text(buttonTitle)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .overlay(
                                RoundedRectangle(cornerRadius: 30)
                                    .stroke(Color.white.opacity(0.6), lineWidth: 1)
                            )
                    }
                    .padding(.horizontal, 40)

                    Spacer().frame(height: 80)
                }
            }
            .navigationDestination(isPresented: $goToSession) {
                LiveSessionView()
            }
        }
    }

    private var buttonTitle: String {
        if bleManager.isConnected { return "SENSORS CONNECTED" }
        if bleManager.isScanning { return "SCANNING…" }
        if bleManager.isConnecting { return "CONNECTING…" }
        return "CONNECT SENSOR"
    }
}

private struct SensorBadge: View {
    let title: String
    let isOn: Bool

    var body: some View {
        HStack(spacing: 8) {
            Circle()
                .frame(width: 10, height: 10)
                .opacity(isOn ? 1 : 0.25)

            Text(title)
                .font(.system(size: 12, weight: .semibold))
                .opacity(isOn ? 1 : 0.45)
        }
        .foregroundColor(.white)
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color.black.opacity(0.25))
        .cornerRadius(18)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.white.opacity(isOn ? 0.35 : 0.12), lineWidth: 1)
        )
    }
}
