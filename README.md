# UIScrollEdgeElementContainerInteraction Workaround

This is an iOS 26+ sample that presents a `UICollectionViewController` inside a `UINavigationController` and uses a plain list layout.

`ListViewController` sets its title to `Scroll Edge Effect`, so the title is displayed by the navigation controller. It displays 40 list items and adds a `PaletteView` overlay to the collection view controller's view.

`PaletteView` subclasses `UIStackView`. It contains a `PaletteBackgroundView` that is inserted as a regular subview at index 0 and constrained to all four edges of the stack view. `PaletteBackgroundView` subclasses `UILabel` and has a clear background. The stack view contains a red `UILabel` with the text `PaletteView` as its arranged subview.

The palette is pinned to the view's safe-area top and to both horizontal edges:

```swift
NSLayoutConstraint.activate([
    paletteView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
    paletteView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
    paletteView.leadingAnchor.constraint(equalTo: view.leadingAnchor)
])
```

The `UIScrollEdgeElementContainerInteraction` is added to `PaletteView`, which is the container for the overlay and its background label. The interaction targets the collection view's top edge, and the top edge effect uses the hard style:

```swift
let interaction = UIScrollEdgeElementContainerInteraction()
interaction.scrollView = collectionView
interaction.edge = .top
paletteView.addInteraction(interaction)

collectionView.topEdgeEffect.style = .hard
```
