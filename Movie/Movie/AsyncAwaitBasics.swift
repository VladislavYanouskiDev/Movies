import SwiftUI

// MARK: - 🎯 ОСНОВЫ ASYNC/AWAIT В SWIFT
// Async/await - это современный способ работы с асинхронным кодом в Swift

// MARK: - 📚 ЧТО ТАКОЕ ASYNC/AWAIT?

/*
 🔍 ЧТО ЭТО ТАКОЕ?
 
 async/await - это способ писать асинхронный код, который выглядит как обычный синхронный код.
 
 📖 ПРОСТЫМИ СЛОВАМИ:
 - async - означает "эта функция может занять время"
 - await - означает "подожди, пока эта функция выполнится"
 
 🆚 РАЗНИЦА С ОБЫЧНЫМ КОДОМ:
 
 ОБЫЧНЫЙ КОД (синхронный):
 func getData() -> String {
     return "Данные готовы!"  // Выполняется сразу
 }
 
 АСИНХРОННЫЙ КОД (async/await):
 func getData() async -> String {
     // Имитируем задержку (например, загрузка из интернета)
     try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 секунды
     return "Данные загружены!"  // Выполняется через 2 секунды
 }
 */

// MARK: - 🏗️ СТРУКТУРА ASYNC ФУНКЦИИ

struct AsyncAwaitBasics: View {
    @State private var result = "Нажмите кнопку для демонстрации"
    @State private var isLoading = false
    
    var body: some View {
        VStack(spacing: 30) {
            // Заголовок
            VStack(spacing: 10) {
                Text("🎯 ОСНОВЫ ASYNC/AWAIT")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
                
                Text("Изучаем асинхронное программирование")
                    .font(.headline)
                    .foregroundColor(.secondary)
            }
            
            // Объяснение
            VStack(alignment: .leading, spacing: 15) {
                Text("📚 Что такое async/await?")
                    .font(.title2)
                    .fontWeight(.bold)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("• async - функция может занять время")
                        .foregroundColor(.green)
                    Text("• await - подожди выполнения")
                        .foregroundColor(.orange)
                    Text("• Код выглядит как обычный, но работает асинхронно")
                        .foregroundColor(.blue)
                }
                .font(.body)
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(15)
            
            // Демонстрация
            VStack(spacing: 20) {
                Text("🚀 ДЕМОНСТРАЦИЯ")
                    .font(.title2)
                    .fontWeight(.bold)
                
                if isLoading {
                    VStack {
                        ProgressView()
                            .scaleEffect(1.5)
                        Text("Выполняется асинхронная операция...")
                            .padding(.top)
                    }
                } else {
                    Text(result)
                        .font(.body)
                        .multilineTextAlignment(.center)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(10)
                }
                
                Button("▶️ Запустить async функцию") {
                    Task {
                        await demonstrateAsyncFunction()
                    }
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(isLoading)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Основы async/await")
    }
    
    // MARK: - 🎯 ПРИМЕР ASYNC ФУНКЦИИ
    
    /*
     📝 ОБЪЯСНЕНИЕ ФУНКЦИИ:
     
     1. func demonstrateAsyncFunction() async
        - async означает, что функция асинхронная
        - Она может быть приостановлена и возобновлена
     
     2. await Task.sleep(nanoseconds: 2_000_000_000)
        - await означает "подожди выполнения"
        - Task.sleep - имитирует задержку (2 секунды)
        - Пока выполняется sleep, приложение НЕ блокируется!
     
     3. Обновление UI происходит в главном потоке
        - DispatchQueue.main.async гарантирует обновление UI
     */
    
    func demonstrateAsyncFunction() async {
        // Обновляем UI в главном потоке
        DispatchQueue.main.async {
            isLoading = true
            result = "⏳ Начинаем асинхронную операцию..."
        }
        
        // Имитируем задержку (например, загрузка данных)
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 секунды
        
        // Обновляем результат в главном потоке
        DispatchQueue.main.async {
            isLoading = false
            result = "✅ Асинхронная операция завершена!\n\n💡 Обратите внимание:\n• Приложение НЕ зависло\n• UI оставался отзывчивым\n• Код выглядит как обычный"
        }
    }
}

// MARK: - 🆚 СРАВНЕНИЕ С СТАРЫМ СПОСОБОМ

struct ComparisonView: View {
    @State private var oldWayResult = "Нажмите для демонстрации старого способа"
    @State private var newWayResult = "Нажмите для демонстрации нового способа"
    @State private var isLoadingOld = false
    @State private var isLoadingNew = false
    
    var body: some View {
        VStack(spacing: 30) {
            Text("🆚 СРАВНЕНИЕ СПОСОБОВ")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.purple)
            
            // Старый способ
            VStack(spacing: 15) {
                Text("📜 СТАРЫЙ СПОСОБ (Completion Handlers)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.red)
                
                Text(oldWayResult)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(10)
                
                if isLoadingOld {
                    ProgressView()
                }
                
                Button("🔄 Старый способ") {
                    demonstrateOldWay()
                }
                .padding()
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(isLoadingOld)
            }
            
            Divider()
            
            // Новый способ
            VStack(spacing: 15) {
                Text("✨ НОВЫЙ СПОСОБ (async/await)")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.green)
                
                Text(newWayResult)
                    .font(.caption)
                    .multilineTextAlignment(.center)
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(10)
                
                if isLoadingNew {
                    ProgressView()
                }
                
                Button("🚀 Новый способ") {
                    Task {
                        await demonstrateNewWay()
                    }
                }
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(10)
                .disabled(isLoadingNew)
            }
            
            Spacer()
        }
        .padding()
        .navigationTitle("Сравнение способов")
    }
    
    // MARK: - 📜 СТАРЫЙ СПОСОБ (Completion Handlers)
    
    /*
     ❌ ПРОБЛЕМЫ СТАРОГО СПОСОБА:
     
     1. "Callback Hell" - вложенные замыкания
     2. Сложно читать и понимать
     3. Трудно обрабатывать ошибки
     4. Легко забыть про weak self
     5. Сложно тестировать
     */
    
    func demonstrateOldWay() {
        isLoadingOld = true
        oldWayResult = "⏳ Выполняется старый способ..."
        
        // Имитируем асинхронную операцию
        DispatchQueue.global().asyncAfter(deadline: .now() + 2.0) {
            // Обновляем UI в главном потоке
            DispatchQueue.main.async {
                self.isLoadingOld = false
                self.oldWayResult = "❌ Старый способ завершен\n\nПроблемы:\n• Сложно читать\n• Callback Hell\n• Трудно обрабатывать ошибки"
            }
        }
    }
    
    // MARK: - ✨ НОВЫЙ СПОСОБ (async/await)
    
    /*
     ✅ ПРЕИМУЩЕСТВА НОВОГО СПОСОБА:
     
     1. Код читается как обычный
     2. Простая обработка ошибок
     3. Нет "Callback Hell"
     4. Легко тестировать
     5. Автоматическое управление памятью
     */
    
    func demonstrateNewWay() async {
        DispatchQueue.main.async {
            isLoadingNew = true
            newWayResult = "⏳ Выполняется новый способ..."
        }
        
        // Имитируем асинхронную операцию
        try? await Task.sleep(nanoseconds: 2_000_000_000)
        
        DispatchQueue.main.async {
            isLoadingNew = false
            newWayResult = "✅ Новый способ завершен\n\nПреимущества:\n• Простой код\n• Легко читать\n• Простая обработка ошибок"
        }
    }
}

#Preview {
    NavigationView {
        AsyncAwaitBasics()
    }
}
