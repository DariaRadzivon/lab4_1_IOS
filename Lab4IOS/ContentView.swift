import SwiftUI

// MARK: - ContentView
struct ContentView: View {
    @State private var isDarkMode: Bool = true
    @State private var nameTextField: String = ""
    @State private var surenameTextField: String = ""
    
    // Стан для 2D обертання фото, керований кнопкою
    @State private var imageZRotation: Double = 0

    private let darkTheme = ThemeColor(
        gradientBg: [
            Color(red: 0.20, green: 0.05, blue: 0.15),  // темний бордо/фуксія
            Color(red: 0.55, green: 0.12, blue: 0.45),  // насичена фуксія
            Color(red: 0.95, green: 0.35, blue: 0.70)   // яскравий рожевий
        ],
        textColor: .white,
        textFieldbackground: Color.white.opacity(0.1),
        textFieldBorder: Color.white.opacity(0.6),
        buttonBackground: .yellow
    )

    private let lightTheme = ThemeColor(
        gradientBg: [
            Color(red: 173/255, green: 216/255, blue: 230/255),
            Color(red: 255/255, green: 182/255, blue: 193/255)
        ],
        textColor: .black,
        textFieldbackground: Color.gray.opacity(0.2),
        textFieldBorder: Color.gray.opacity(0.6),
        buttonBackground: Color(red: 173/255, green: 216/255, blue: 230/255)
    )

    var body: some View {
        ZStack {
            LinearGradient(
                colors: isDarkMode ? darkTheme.gradientBg : lightTheme.gradientBg,
                startPoint: .topLeading,
                endPoint: .bottomLeading
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                ToggleThemeStack(
                    themeColor: isDarkMode ? darkTheme : lightTheme,
                    isDarkMode: $isDarkMode
                )

                ScrollView(.vertical, showsIndicators: true) {
                    VStack(spacing: 20) {
                        // 1. Передаємо Z-обертання в ProfileImageView
                        ProfileImageView(imageZRotation: $imageZRotation)
                        
                        DescriptionView(themeColor: isDarkMode ? darkTheme : lightTheme)
                        
                        // 2. Передаємо Z-обертання в InputDataView
                        InputDataView(
                            nameTextField: $nameTextField,
                            surenameTextField: $surenameTextField,
                            themeColor: isDarkMode ? darkTheme : lightTheme,
                            imageZRotation: $imageZRotation // Передаємо прив'язку
                        )
                    }
                    .padding(.bottom, 30)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
        }
        .onTapGesture {
            hideKeyboard()
        }
    }
}

// MARK: - Theme
struct ThemeColor {
    var gradientBg: [Color]
    var textColor: Color
    var textFieldbackground: Color
    var textFieldBorder: Color
    var buttonBackground: Color
}

// MARK: - ToggleThemeStack
struct ToggleThemeStack: View {
    var themeColor: ThemeColor
    @Binding var isDarkMode: Bool

    var body: some View {
        HStack(spacing: 20) {
            Spacer()
            Text(isDarkMode ? "Темна тема" : "Світла тема")
                .foregroundColor(themeColor.textColor)
                .fontWeight(.bold)
            Toggle("", isOn: $isDarkMode)
                .labelsHidden()
                .toggleStyle(SwitchToggleStyle(tint: .yellow))
        }
        .padding()
    }
}

// MARK: - ProfileImageView
struct ProfileImageView: View {
    // 3. Стан для 3D нахилу (локальний)
    @State private var imageYRotation: Double = 0
    
    // 4. Отримуємо прив'язку до 2D обертання
    @Binding var imageZRotation: Double
    
    var body: some View {
        HStack {
            Spacer()
            Image("Image")
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(minWidth: 150, maxWidth: 250)
                // 5. Застосовуємо 3D ефект (нахил)
                .rotation3DEffect(
                    .degrees(imageYRotation),
                    axis: (x: 0.0, y: 1.0, z: 0.0)
                )
                // 6. Застосовуємо 2D ефект (обертання)
                .rotationEffect(.degrees(imageZRotation))
                .clipShape(Circle())
                // 7. Оверлей для 3D нахилу
                .overlay(
                    HStack(spacing: 0) {
                        // Ліва невидима частина
                        Color.clear
                            .contentShape(Circle())
                            .onTapGesture(count: 1) { // Одинарний тап ліворуч
                                animate3DTilt(yRotation: -25) // Нахил вліво
                            }
                        
                        // Права невидима частина
                        Color.clear
                            .contentShape(Circle())
                            .onTapGesture(count: 1) { // Одинарний тап праворуч
                                animate3DTilt(yRotation: 25) // Нахил вправо
                            }
                    }
                    .clipShape(Circle())
                )
                .padding()
            Spacer()
        }
    }
    
    // Допоміжна функція для анімації 3D нахилу
    private func animate3DTilt(yRotation: Double) {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
            self.imageYRotation = yRotation
        }
        
        // Повертаємо у вихідне положення
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            withAnimation(.spring(response: 0.4, dampingFraction: 0.5)) {
                self.imageYRotation = 0
            }
        }
    }
}

// MARK: - DescriptionView
struct DescriptionView: View {
    var themeColor: ThemeColor

    var body: some View {
        VStack(spacing: 10) {
            Text("My name is Lina")
                .foregroundColor(themeColor.textColor)
                .fontWeight(.heavy)
                .font(.title)
                .padding(.top)

            Text("Lina Kostenko (born 1930) is one of Ukraine’s most celebrated poets and a leading voice of the Sixtiers movement. Her writing is admired for its intellectual depth, moral courage, and unmistakable clarity of language. Through poetry and prose, she explores dignity, freedom, and personal responsibility — themes that remain deeply relevant today.")
                .font(.caption)
                .foregroundColor(themeColor.textColor.opacity(0.9))
                .padding(.horizontal)
        }
    }
}

// MARK: - InputDataView
struct InputDataView: View {
    @Binding var nameTextField: String
    @Binding var surenameTextField: String

    var themeColor: ThemeColor
    @FocusState private var focusedField: Field?
    
    // 8. Отримуємо прив'язку до 2D обертання фото
    @Binding var imageZRotation: Double

    enum Field {
        case name
        case surname
    }

    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Text("Ваше ім'я: ")
                    .font(.headline)
                    .foregroundColor(themeColor.textColor)
                Spacer()
                TextField("Введіть ім'я", text: $nameTextField)
                    .padding(10)
                    .background(themeColor.textFieldbackground)
                    .foregroundColor(themeColor.textColor)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(themeColor.textFieldBorder, lineWidth: 1)
                    )
                    .frame(maxWidth: 210)
                    .shadow(color: .black.opacity(0.3), radius: 10, x: 2, y: 2)
                    .focused($focusedField, equals: .name)
            }
            .padding(.horizontal)

            HStack {
                Text("Ваше прізвище: ")
                    .font(.headline)
                    .foregroundColor(themeColor.textColor)
                Spacer()
                TextField("Введіть прізвище", text: $surenameTextField)
                    .padding(10)
                    .background(themeColor.textFieldbackground)
                    .foregroundColor(themeColor.textColor)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(themeColor.textFieldBorder, lineWidth: 1)
                    )
                    .frame(maxWidth: 210)
                    .shadow(color: .black.opacity(0.3), radius: 10, x: 2, y: 2)
                    .focused($focusedField, equals: .surname)
            }
            .padding(.horizontal)

            // 9. Знову замінюємо Button на Text для кастомних жестів
            Text("Відправити")
                .padding(10)
                .foregroundColor(themeColor.textColor)
                .background(themeColor.buttonBackground)
                .cornerRadius(10)
                .font(.title2)
                .shadow(color: .black.opacity(0.3), radius: 5, x: 2, y: 2)
                // 10. Подвійний тап на кнопку
                .onTapGesture(count: 2) {
                    // Виконуємо дію кнопки
                    print("Прізвище: ", surenameTextField)
                    print("Ім'я: ", nameTextField)
                    hideKeyboard()
                    
                    // Обертаємо фото вправо
                    withAnimation(.easeInOut(duration: 0.7)) {
                        imageZRotation += 360
                    }
                }
                // 11. Одинарний тап на кнопку
                .onTapGesture(count: 1) {
                    // Виконуємо дію кнопки
                    print("Прізвище: ", surenameTextField)
                    print("Ім'я: ", nameTextField)
                    hideKeyboard()
                    
                    // Обертаємо фото вліво
                    withAnimation(.easeInOut(duration: 0.7)) {
                        imageZRotation -= 360
                    }
                }
                .padding(.top)
        }
        .padding(.top)
    }
}

// MARK: - Hide Keyboard
extension View {
    func hideKeyboard() {
        UIApplication.shared.sendAction(
            #selector(UIResponder.resignFirstResponder),
            to: nil, from: nil, for: nil
        )
    }
}

#Preview {
    ContentView()
}
