/*
 MARK: - ПОДРОБНОЕ ОБЪЯСНЕНИЕ guard let + weak self
 
 Этот файл объясняет зачем нужен guard let в сочетании с weak self
 и какие проблемы это решает в iOS разработке.
 */

import Foundation

// MARK: - Проблема 1: Retain Cycle (Циклические ссылки)

/*
 ПРОБЛЕМА:
 Когда мы используем strong self в замыкании, создается циклическая ссылка:
 
 ViewController -> замыкание -> self -> ViewController
 
 Это означает, что ViewController никогда не будет удален из памяти!
 */

class ProblematicClass {
    var name: String
    var completion: (() -> Void)?
    
    init(name: String) {
        self.name = name
        print("✅ \(name) создан")
    }
    
    func setupProblematicCode() {
        // ПЛОХО: strong self создает retain cycle
        completion = {
            print("Выполняем код для \(self.name)") // ❌ self удерживает объект
        }
    }
    
    deinit {
        print("❌ \(name) НЕ удален из памяти (retain cycle!)")
    }
}

// MARK: - Проблема 2: Краши при обращении к удаленному объекту

/*
 ПРОБЛЕМА:
 Если объект удален, но замыкание все еще пытается к нему обратиться,
 приложение крашится с ошибкой "EXC_BAD_ACCESS"
 */

class CrashyClass {
    var data: String = "Важные данные"
    
    func dangerousAsyncOperation() {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
            // ПЛОХО: Если объект удален, это вызовет краш!
            print(self.data) // ❌ Может быть краш
        }
    }
    
    deinit {
        print("❌ CrashyClass удален")
    }
}

// MARK: - Решение: weak self + guard let

class SafeClass {
    var name: String
    var data: String = "Безопасные данные"
    
    init(name: String) {
        self.name = name
        print("✅ \(name) создан")
    }
    
    func setupSafeCode() {
        // ХОРОШО: weak self предотвращает retain cycle
        DispatchQueue.global().asyncAfter(deadline: .now() + 1) { [weak self] in
            // guard let проверяет, что self еще существует
            guard let self = self else {
                print("✅ Объект уже удален, безопасно выходим")
                return
            }
            
            // Теперь все обращения к self безопасны!
            print("✅ Безопасно обращаемся к \(self.name): \(self.data)")
        }
    }
    
    deinit {
        print("✅ \(name) корректно удален из памяти")
    }
}

// MARK: - Практические примеры использования

class NetworkManager {
    static let shared = NetworkManager()
    private init() {}
    
    func fetchUserData(userId: String, completion: @escaping (Result<User, Error>) -> Void) {
        // Симуляция сетевого запроса
        DispatchQueue.global().asyncAfter(deadline: .now() + 2) {
            let user = User(id: userId, name: "Пользователь \(userId)")
            completion(.success(user))
        }
    }
}

struct User {
    let id: String
    let name: String
}

class UserProfileViewController {
    let userId: String
    let nameLabel = UILabel()
    
    init(userId: String) {
        self.userId = userId
        print("✅ UserProfileViewController создан для пользователя \(userId)")
    }
    
    func loadUserData() {
        // ПРАВИЛЬНО: Используем weak self
        NetworkManager.shared.fetchUserData(userId: userId) { [weak self] result in
            // guard let проверяет существование self
            guard let self = self else {
                print("✅ Контроллер уже удален, не обновляем UI")
                return
            }
            
            // Безопасно обновляем UI
            DispatchQueue.main.async {
                switch result {
                case .success(let user):
                    self.nameLabel.text = user.name
                    print("✅ UI обновлен для пользователя: \(user.name)")
                case .failure(let error):
                    self.nameLabel.text = "Ошибка загрузки"
                    print("✅ Показана ошибка: \(error.localizedDescription)")
                }
            }
        }
    }
    
    deinit {
        print("✅ UserProfileViewController удален")
    }
}

// MARK: - Демонстрация проблем и решений

func demonstrateProblems() {
    print("\n=== ДЕМОНСТРАЦИЯ ПРОБЛЕМ ===")
    
    // Проблема 1: Retain Cycle
    print("\n1. Retain Cycle:")
    let problematic = ProblematicClass(name: "Проблемный объект")
    problematic.setupProblematicCode()
    // Объект не будет удален из-за retain cycle!
    
    // Проблема 2: Потенциальный краш
    print("\n2. Потенциальный краш:")
    let crashy = CrashyClass()
    crashy.dangerousAsyncOperation()
    // Если объект удалится до выполнения замыкания - краш!
}

func demonstrateSolutions() {
    print("\n=== ДЕМОНСТРАЦИЯ РЕШЕНИЙ ===")
    
    // Решение: weak self + guard let
    print("\n1. Безопасный код:")
    let safe = SafeClass(name: "Безопасный объект")
    safe.setupSafeCode()
    // Объект будет корректно удален
    
    // Практический пример
    print("\n2. Практический пример:")
    let profileVC = UserProfileViewController(userId: "123")
    profileVC.loadUserData()
    // Контроллер безопасно обрабатывает асинхронные операции
}

// MARK: - Ключевые принципы

/*
 КЛЮЧЕВЫЕ ПРИНЦИПЫ ИСПОЛЬЗОВАНИЯ guard let + weak self:
 
 1. ВСЕГДА используйте [weak self] в замыканиях, которые могут пережить объект
 2. ВСЕГДА проверяйте guard let self = self перед обращением к self
 3. Это предотвращает:
    - Утечки памяти (memory leaks)
    - Краши приложения (crashes)
    - Неконсистентность UI (UI inconsistency)
 
 4. Альтернативы guard let:
    - if let self = self { ... }
    - self?.someMethod() (но это создает опциональные цепочки)
 
 5. Когда НЕ использовать weak self:
    - В синхронных операциях
    - Когда замыкание точно не переживет объект
    - В простых случаях без риска retain cycle
 */

// Запуск демонстрации
demonstrateProblems()
demonstrateSolutions()
