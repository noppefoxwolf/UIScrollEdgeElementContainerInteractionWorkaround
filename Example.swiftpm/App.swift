import SwiftUI
import UIKit

final class PaletteBackgroundView: UILabel {
    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        backgroundColor = .clear
    }
}

final class PaletteView: UIStackView {
    private let backgroundView = PaletteBackgroundView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configure()
    }

    required init(coder: NSCoder) {
        super.init(coder: coder)
        configure()
    }

    private func configure() {
        axis = .vertical

        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        insertSubview(backgroundView, at: 0)

        NSLayoutConstraint.activate([
            backgroundView.leadingAnchor.constraint(equalTo: leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: trailingAnchor),
            backgroundView.topAnchor.constraint(equalTo: topAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}

final class ListViewController: UICollectionViewController {
    private let paletteView = PaletteView()
    private var dataSource: UICollectionViewDiffableDataSource<Int, Int>!

    init() {
        super.init(collectionViewLayout: UICollectionViewCompositionalLayout.list(using: .init(appearance: .plain)))
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        title = "Scroll Edge Effect"
        collectionView.backgroundColor = .systemBackground
        collectionView.register(UICollectionViewListCell.self, forCellWithReuseIdentifier: "Cell")

        configureDataSource()
        configurePaletteView()
        applyInitialSnapshot()
    }

    private func configureDataSource() {
        dataSource = UICollectionViewDiffableDataSource<Int, Int>(
            collectionView: collectionView
        ) { collectionView, indexPath, itemIdentifier in
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: "Cell",
                for: indexPath
            ) as! UICollectionViewListCell

            var content = UIListContentConfiguration.cell()
            content.text = "Item \(itemIdentifier + 1)"
            cell.contentConfiguration = content
            return cell
        }
    }

    private func configurePaletteView() {
        let titleLabel = UILabel()
        titleLabel.text = "PaletteView"
        titleLabel.textColor = .systemRed
        paletteView.addArrangedSubview(titleLabel)
        
        paletteView.layoutMargins = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
        paletteView.isLayoutMarginsRelativeArrangement = true
        paletteView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(paletteView)

        NSLayoutConstraint.activate([
            paletteView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            paletteView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            paletteView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
        ])

        // The interaction is installed on the container that owns the overlay view.
        // Its descendants are then used to build the edge effect's shape.
        let interaction = UIScrollEdgeElementContainerInteraction()
        interaction.scrollView = collectionView
        interaction.edge = .top
        paletteView.addInteraction(interaction)

        collectionView.topEdgeEffect.style = .hard
    }
    
    private func applyInitialSnapshot() {
        var snapshot = NSDiffableDataSourceSnapshot<Int, Int>()
        snapshot.appendSections([0])
        snapshot.appendItems(Array(0..<40), toSection: 0)
        dataSource.apply(snapshot, animatingDifferences: false)
    }
}

struct ListViewControllerRepresentable: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> UINavigationController {
        UINavigationController(rootViewController: ListViewController())
    }

    func updateUIViewController(_ viewController: UINavigationController, context: Context) {}
}

@main
struct App: SwiftUI.App {
    var body: some Scene {
        WindowGroup {
            ListViewControllerRepresentable()
                .ignoresSafeArea()
        }
    }
}
