//
//  OnboardingViewController.swift
//  Rexels
//
//  Created by diana on 10.10.2025.
//

import UIKit

class OnboardingViewController: UIViewController {
    
    static let KEY: String = "UserDidSeeOnboarding"
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var skipButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var pageControl: UIPageControl!
    
    var pages: [OnboardingModel] = [] {
        didSet {
            pageControl.numberOfPages = pages.count
            collectionView.reloadData()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        collectionView.register(UINib(nibName: OnboardingCollectionViewCell.identifier, bundle: nil),
                                forCellWithReuseIdentifier: OnboardingCollectionViewCell.identifier)
        
        collectionView.dataSource = self
        collectionView.delegate = self
        
        generatePages()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        skipButton.layer.cornerRadius = skipButton.frame.height / 2
        nextButton.layer.cornerRadius = nextButton.frame.height / 2
    }
    
    func generatePages() {
        pages = [
            OnboardingModel(image: "Finances1", title: "Friendly Broker", subtitle: "Friendly broker is a must have if you want to be successful in your financial life."),
            OnboardingModel(image: "Finances2", title: "Great Analytics", subtitle: "Amazing analytics for you to keep track of your stocks, expenses, savings and your currencies."),
            OnboardingModel(image: "Finances3", title: "Compare Stocks", subtitle: "Compare your stocks easily with the help of the free buil-in compare feature in the app.")
        ]
    }
    
    @IBAction func skipButtonClicked(_ sender: UIButton) {
        start()
    }
    
    @IBAction func nextButtonClicked(_ sender: UIButton) {
        if pageControl.currentPage == pageControl.numberOfPages - 1 {
            start()
        } else {
            pageControl.currentPage += 1
            collectionView.scrollToItem(at: IndexPath(item: pageControl.currentPage, section: 0), at: .centeredHorizontally, animated: true)
            
            handlePageChanges()
        }
    }
    
    func start() {
        UserDefaults.standard.set(true, forKey: OnboardingViewController.KEY)
        
        let mainVC = MainViewController()
        let navC = UINavigationController(rootViewController: mainVC)
        view.window?.rootViewController = navC
        view.window?.makeKeyAndVisible()
        
        
    }
    
    func handlePageChanges() {
        if pageControl.currentPage == pageControl.numberOfPages - 1 {
            skipButton.isHidden = true
            nextButton.setTitle("Start", for: .normal)
        } else {
            skipButton.isHidden = false
            nextButton.setTitle("Next", for: .normal)
        }
    }
}


extension OnboardingViewController : UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return pages.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: OnboardingCollectionViewCell.identifier, for: indexPath) as!
        OnboardingCollectionViewCell
        
        
        let onboardingModel = pages[indexPath.item]
        cell.setup(onboardingModel: onboardingModel)
        
        return cell
    }
}


extension OnboardingViewController : UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return collectionView.frame.size
    }
}


extension OnboardingViewController : UIScrollViewDelegate{
    
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        print("scrollViewDidEndDecelerating at offset x : \(scrollView.contentOffset.x)")
        print("scrollView.frame.width: \(scrollView.frame.width)")
        
        pageControl.currentPage = Int( scrollView.contentOffset.x / scrollView.frame.width )
        print("pageControl.currentPage = \(pageControl.currentPage)")
        
        handlePageChanges()
    }
    
}
