import SwiftUI

struct RecycleOrderView: View {
    @EnvironmentObject var locManager: LocalizationManager
    @State private var senderName = ""
    @State private var phoneNumber = ""
    @State private var courierCompany = "Select Courier"
    @State private var trackingNumber = ""
    @State private var deviceDetails = ""
    
    @State private var isSubmitting = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    let couriers = ["Select Courier", "FedEx Logistics", "UPS Industrial", "DHL Global Forwarding", "Private Fleet"]
    
    var body: some View {
        ZStack(alignment: .top) {
            Color(hex: "F8F9FA").ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 24) {
                    Spacer().frame(height: 60) // Header offset
                    
                    // Page Title
                    VStack(alignment: .leading, spacing: 4) {
                        Text(locManager.t("submit_shipment"))
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(Color(hex: "191c1d"))
                        Text(locManager.t("shipment_subtitle"))
                            .font(.system(size: 15))
                            .foregroundColor(Color(hex: "3f4948"))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Protocol Card
                    ProtocolCardView()
                    
                    // Shipping Form
                    VStack(spacing: 20) {
                        CustomTextField(label: locManager.t("sender_name"), placeholder: "Enterprise Logistics Dept.", text: $senderName)
                        CustomTextField(label: locManager.t("phone_number"), placeholder: "+1 (555) 000-0000", text: $phoneNumber)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(locManager.t("courier_company"))
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(hex: "6f7978"))
                            
                            Menu {
                                ForEach(couriers, id: \.self) { courier in
                                    Button(courier == "Select Courier" ? locManager.t("select_courier") : courier) { courierCompany = courier }
                                }
                            } label: {
                                HStack {
                                    Text(courierCompany == "Select Courier" ? locManager.t("select_courier") : courierCompany)
                                        .foregroundColor(courierCompany == "Select Courier" ? .secondary : .primary)
                                    Spacer()
                                    Image(systemName: "chevron.down")
                                        .font(.system(size: 14, weight: .bold))
                                        .foregroundColor(.secondary)
                                }
                                .padding(.horizontal, 16)
                                .frame(height: 56)
                                .background(Color(hex: "F8F9FA"))
                                .cornerRadius(12)
                            }
                        }
                        
                        CustomTextField(label: locManager.t("tracking_number"), placeholder: "TRK-992-001-X", text: $trackingNumber)
                        
                        VStack(alignment: .leading, spacing: 8) {
                            Text(locManager.t("device_details"))
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(Color(hex: "6f7978"))
                            
                            TextEditor(text: $deviceDetails)
                                .padding(12)
                                .frame(height: 120)
                                .background(Color(hex: "F8F9FA"))
                                .cornerRadius(12)
                                .overlay(
                                    Group {
                                        if deviceDetails.isEmpty {
                                            Text("List item types, quantities, and serial numbers...")
                                                .foregroundColor(.secondary)
                                                .padding(.leading, 16)
                                                .padding(.top, 20)
                                        }
                                    },
                                    alignment: .topLeading
                                )
                        }
                    }
                    
                    // Visual Documentation
                    VStack(alignment: .leading, spacing: 12) {
                        Text(locManager.t("visual_documentation"))
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(Color(hex: "6f7978"))
                        
                        HStack(spacing: 12) {
                            ImageUploadPlaceholder(icon: "camera.fill", label: locManager.t("pallet"))
                            ImageUploadPlaceholder(icon: "barcode.viewfinder", label: locManager.t("label"))
                            
                            // Sample Image Placeholder
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(hex: "176968").opacity(0.1))
                                .frame(width: 100, height: 100)
                                .overlay(
                                    Image(systemName: "shippingbox.fill")
                                        .foregroundColor(Color(hex: "176968"))
                                )
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    // Submit Button
                    Button(action: { submitForm() }) {
                        if isSubmitting {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .frame(height: 64)
                                .background(Color(hex: "004444"))
                                .cornerRadius(12)
                        } else {
                            Text(locManager.t("submit_shipment"))
                                .font(.system(size: 18, weight: .bold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .frame(height: 64)
                                .background(Color(hex: "004444"))
                                .cornerRadius(12)
                                .shadow(color: Color(hex: "004444").opacity(0.2), radius: 10, y: 5)
                        }
                    }
                    .disabled(isSubmitting)
                    .padding(.top, 8)
                    
                    // Progress Visual
                    ProgressVisualView()
                    
                    Spacer().frame(height: 100) // TabBar offset
                }
                .padding(.horizontal, 20)
            }
            
            // Top App Bar
            OrderHeaderView()
        }
        .alert("Order Status", isPresented: $showAlert) {
            Button("OK", role: .cancel) {
                if alertMessage.contains("Successfully") {
                    // Reset form on success
                    senderName = ""
                    phoneNumber = ""
                    courierCompany = "Select Courier"
                    trackingNumber = ""
                    deviceDetails = ""
                }
            }
        } message: {
            Text(alertMessage)
        }
    }
    
    private func submitForm() {
        guard !senderName.isEmpty, !phoneNumber.isEmpty, courierCompany != "Select Courier", !trackingNumber.isEmpty else {
            alertMessage = "Please fill in all required fields."
            showAlert = true
            return
        }
        
        isSubmitting = true
        
        Task {
            do {
                if let orderId = try await APIService.shared.submitOrder(
                    senderName: senderName,
                    phone: phoneNumber,
                    courier: courierCompany,
                    tracking: trackingNumber,
                    details: deviceDetails
                ) {
                    await MainActor.run {
                        alertMessage = "Successfully submitted order ID: \(orderId.prefix(8))"
                        showAlert = true
                        isSubmitting = false
                    }
                }
            } catch {
                await MainActor.run {
                    alertMessage = "Failed to submit order: \(error.localizedDescription)"
                    showAlert = true
                    isSubmitting = false
                }
            }
        }
    }
}

// MARK: - Subviews

struct OrderHeaderView: View {
    @State private var showingChat = false

    var body: some View {
        HStack {
            HStack(spacing: 12) {
                Image(systemName: "shippingbox.circle.fill")
                    .resizable()
                    .foregroundColor(Color(hex: "005e5d"))
                    .frame(width: 40, height: 40)
                    .background(Color.white)
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Color.black.opacity(0.1), lineWidth: 1))
                
                Text("RecycleHub")
                    .font(.system(size: 22, weight: .bold, design: .rounded))
                    .foregroundColor(Color(hex: "176968"))
            }
            Spacer()
            HStack(spacing: 12) {
                Button(action: {}) {
                    Image(systemName: "clock.arrow.circlepath")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: "004444"))
                }
                Button(action: { showingChat = true }) {
                    Image(systemName: "headphones")
                        .font(.system(size: 20))
                        .foregroundColor(Color(hex: "004444"))
                }
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 60)
        .background(
            Color.white.opacity(0.8)
                .background(.ultraThinMaterial)
        )
        .overlay(
            VStack {
                Spacer()
                Divider().opacity(0.5)
            }
        )
        .fullScreenCover(isPresented: $showingChat) {
            ChatView()
        }
    }
}

struct ProtocolCardView: View {
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color(hex: "005e5d"))
                    .frame(width: 40, height: 40)
                Image(systemName: "info.circle.fill")
                    .foregroundColor(.white)
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Recycling Protocol")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(Color(hex: "005e5d"))
                
                VStack(alignment: .leading, spacing: 4) {
                    ProtocolItem(text: "All devices must be wiped of data.")
                    ProtocolItem(text: "Separate lithium batteries into fire-safe containers.")
                    ProtocolItem(text: "Ensure tracking numbers are visible.")
                }
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.white)
        .cornerRadius(20)
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(Color.black.opacity(0.05), lineWidth: 1))
    }
}

struct ProtocolItem: View {
    let text: String
    var body: some View {
        HStack(alignment: .top, spacing: 6) {
            Text("•").foregroundColor(Color(hex: "005e5d"))
            Text(text)
                .font(.system(size: 14))
                .foregroundColor(Color(hex: "3f4948"))
        }
    }
}

struct CustomTextField: View {
    let label: String
    let placeholder: String
    @Binding var text: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(label)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(Color(hex: "6f7978"))
                .padding(.leading, 4)
            
            TextField(placeholder, text: $text)
                .padding(.horizontal, 16)
                .frame(height: 56)
                .background(Color(hex: "F8F9FA"))
                .cornerRadius(12)
        }
    }
}

struct ImageUploadPlaceholder: View {
    let icon: String
    let label: String
    
    var body: some View {
        Button(action: {}) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                Text(label.uppercased())
                    .font(.system(size: 10, weight: .bold))
            }
            .foregroundColor(Color(hex: "6f7978"))
            .frame(width: 100, height: 100)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(hex: "bec9c8"), style: StrokeStyle(lineWidth: 2, dash: [4]))
                    .background(Color(hex: "f1f3f4"))
            )
            .cornerRadius(12)
        }
    }
}

struct ProgressVisualView: View {
    var body: some View {
        HStack(spacing: 0) {
            ProgressStep(title: "Draft", isActive: true)
            ProgressStep(title: "Manifest", isActive: true)
            ProgressStep(title: "Shipping", isActive: false)
            ProgressStep(title: "Arrival", isActive: false)
        }
        .padding(16)
        .background(Color(hex: "edeeef"))
        .cornerRadius(16)
    }
}

struct ProgressStep: View {
    let title: String
    let isActive: Bool
    
    var body: some View {
        VStack(spacing: 8) {
            Circle()
                .fill(isActive ? Color(hex: "004444") : Color(hex: "6f7978").opacity(0.3))
                .frame(width: 8, height: 8)
            
            Rectangle()
                .fill(isActive ? Color(hex: "004444") : Color(hex: "6f7978").opacity(0.3))
                .frame(height: 2)
            
            Text(title.uppercased())
                .font(.system(size: 10, weight: .bold))
                .foregroundColor(isActive ? Color(hex: "004444") : Color(hex: "6f7978").opacity(0.5))
        }
        .frame(maxWidth: .infinity)
    }
}

struct RecycleOrderView_Previews: PreviewProvider {
    static var previews: some View {
        RecycleOrderView()
    }
}
