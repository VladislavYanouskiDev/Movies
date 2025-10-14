import UIKit
import PlaygroundSupport

// MARK: - Простой пример БЕЗ guard let (ПРОБЛЕМА)
class BadViewController: UIViewController {
    let label = UILabel()
    let spinner = UIActivityIndicatorView(style: .large)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .red
        
        // Настройка UI
        label.text = "ПЛОХОЙ КОД - БЕЗ guard let"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)
        spinner.startAnimating()
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 20)
        ])
        
        // ПЛОХОЙ КОД: БЕЗ guard let
        fetchData { [weak self] result in
            // ПРОБЛЕМА: self может стать nil между операциями!
            self?.spinner.stopAnimating()  // ← Выполнится
            
            // ← ЗДЕСЬ self может стать nil!
            
            switch result {
            case .success(let text):
                self?.label.text = "✅ " + text  // ← Может НЕ выполниться!
            case .failure(let error):
                self?.label.text = "❌ " + error.localizedDescription  // ← Может НЕ выполниться!
            }
        }
        
        // Симуляция: пользователь закрыл экран
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.dismiss(animated: true)
        }
    }
    
    func fetchData(completion: @escaping (Result<String, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
            completion(.success("Данные загружены"))
        }
    }
}

// MARK: - Правильный пример С guard let (РЕШЕНИЕ)
class GoodViewController: UIViewController {
    let label = UILabel()
    let spinner = UIActivityIndicatorView(style: .large)
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .green
        
        // Настройка UI
        label.text = "ХОРОШИЙ КОД - С guard let"
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(label)
        
        spinner.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(spinner)
        spinner.startAnimating()
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),
            label.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            spinner.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            spinner.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 20)
        ])
        
        // ХОРОШИЙ КОД: С guard let
        fetchData { [weak self] result in
            // guard let проверяет что self существует
            guard let self = self else {
                print("Контроллер удален, безопасно выходим")
                return
            }
            
            // ВСЕ операции выполняются атомарно!
            self.spinner.stopAnimating()
            
            switch result {
            case .success(let text):
                self.label.text = "✅ " + text
            case .failure(let error):
                self.label.text = "❌ " + error.localizedDescription
            }
        }
        
        // Симуляция: пользователь закрыл экран
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            self.dismiss(animated: true)
        }
    }
    
    func fetchData(completion: @escaping (Result<String, Error>) -> Void) {
        DispatchQueue.global().asyncAfter(deadline: .now() + 1) {
            completion(.success("Данные загружены"))
        }
    }
}

// MARK: - Главный контроллер с кнопками
class MainViewController: UIViewController {
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 20
        stackView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stackView)
        
        let badButton = UIButton(type: .system)
        badButton.setTitle("ПЛОХОЙ КОД (БЕЗ guard let)", for: .normal)
        badButton.backgroundColor = .systemRed
        badButton.setTitleColor(.white, for: .normal)
        badButton.layer.cornerRadius = 8
        badButton.addTarget(self, action: #selector(showBadCode), for: .touchUpInside)
        
        let goodButton = UIButton(type: .system)
        goodButton.setTitle("ХОРОШИЙ КОД (С guard let)", for: .normal)
        goodButton.backgroundColor = .systemGreen
        goodButton.setTitleColor(.white, for: .normal)
        goodButton.layer.cornerRadius = 8
        goodButton.addTarget(self, action: #selector(showGoodCode), for: .touchUpInside)
        
        stackView.addArrangedSubview(badButton)
        stackView.addArrangedSubview(goodButton)
        
        NSLayoutConstraint.activate([
            stackView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            stackView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stackView.widthAnchor.constraint(equalToConstant: 250),
            
            badButton.heightAnchor.constraint(equalToConstant: 50),
            goodButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }
    
    @objc private func showBadCode() {
        let badVC = BadViewController()
        present(badVC, animated: true)
    }
    
    @objc private func showGoodCode() {
        let goodVC = GoodViewController()
        present(goodVC, animated: true)
    }
}

// Запуск
PlaygroundPage.current.liveView = MainViewController()
PlaygroundPage.current.needsIndefiniteExecution = true