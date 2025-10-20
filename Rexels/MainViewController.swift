//
//  MainViewController.swift
//  Rexels
//
//  Created by diana on 13.10.2025.
//

import UIKit

class MainViewController: UIViewController {
    
    @IBOutlet weak var searchBar: UISearchBar!
    @IBOutlet weak var searchHistoryCollectionView: UICollectionView!
    @IBOutlet weak var imageCollectionView: UICollectionView!
    
    
    var searchPhotosResponse : SearchPhotosResponse? {
        didSet {
            imageCollectionView.reloadData()
        }
    }
    
    var photos : [Photo]{
        return searchPhotosResponse?.photos ?? []
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        navigationItem.title = "Pexels"
        
        searchBar.delegate = self
        
        // Image CollectionView SETUP
        imageCollectionView.contentInset = UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 4)
        imageCollectionView.register(UINib(nibName: PhotoCollectionViewCell.identifier, bundle: nil), forCellWithReuseIdentifier: PhotoCollectionViewCell.identifier)
        imageCollectionView.dataSource = self
        imageCollectionView.delegate = self
    }
 
    func search() {
        
        guard let searchText = searchBar.text else {
            print("Search bar text is nil")
            return
        }
        
        guard !searchText.isEmpty else {
            print("Search bar text is empty")
            return
        }
        let endpoint:  String = "https://api.pexels.com/v1/search"
        guard var  urlComponents = URLComponents(string: endpoint) else
        {
            print("Couldn't create URLComponents instance from endpoint - \(endpoint)")
            return
        }
        
        let parameters = [
            URLQueryItem(name: "query", value: searchText),
            URLQueryItem(name: "per_page", value: "10")
        ]
        urlComponents.queryItems = parameters
        
        guard let url: URL = urlComponents.url else {
            print("URL is nil")
            return
        }
        
        var urlRequest: URLRequest = URLRequest(url: url)
        urlRequest.httpMethod = "GET"
//        urlRequest.httpMethod = "POST"
        
         
//        let parameters : [String: Any] = [
//            "query": searchText,
//            "per_page": 10
//        ]
//        
//        urlRequest.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
        
        let APIKey : String = "hPZiUaKWfnmhTPr5nqarr0oFvE7yWcaAFzdlwdeNm8T9vrOiaiGbdiPJ"
        urlRequest.addValue(APIKey, forHTTPHeaderField: "Authorization")
        
        let urlSession = URLSession(configuration: .default)
        let dataTask: URLSessionDataTask = urlSession.dataTask(with: urlRequest,completionHandler: searchPhotosHandler(data:urlResponse:error:))
        
        dataTask.resume()
    }
     
    func searchPhotosHandler( data: Data? , urlResponse: URLResponse? , error: Error?) {
        print("Method searchPhotosHandler was called")
        
        
        if let error = error {
            print("Search Photos endpoint error - \(error.localizedDescription)")
        } else if let data = data {
            
            do {
//                let jsonObject = try JSONSerialization.jsonObject(with: data)
//                print("Search Photos endpoint jsonObject - \(jsonObject)")
                
                
                let searchPhotosResponse = try JSONDecoder().decode( SearchPhotosResponse.self, from: data)
                print("Search Photos endpoint searchPhotosResponse - \(searchPhotosResponse)")
                self.searchPhotosResponse = searchPhotosResponse
            } catch let error {
                print("Search Photos endpoint data - \(error.localizedDescription)")
            }
        }
        
        if let urlResponse = urlResponse, let httpResponce = urlResponse as? HTTPURLResponse {
            print("Search Photos endpoint http response status code - \(httpResponce.statusCode)")
        }
    }
}


extension MainViewController: UISearchBarDelegate {
    func searchBarTextDidBeginEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = true
    }
    
    func searchBarCancelButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
    }
    func searchBarTextDidEndEditing(_ searchBar: UISearchBar) {
        searchBar.showsCancelButton = false
    }
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        search()
    }
    
}

extension MainViewController: UICollectionViewDataSource {
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
   
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return photos.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: PhotoCollectionViewCell.identifier, for: indexPath) as! PhotoCollectionViewCell
        cell.setup(photo: self.photos[indexPath.item])
        return cell
    }
}


extension MainViewController: UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let flowLayout: UICollectionViewFlowLayout? = collectionViewLayout as? UICollectionViewFlowLayout
        
        let horizontalSpacing : CGFloat = ( flowLayout?.minimumInteritemSpacing ?? 0 ) + collectionView.contentInset.left + collectionView.contentInset.right
        let width : CGFloat = ( collectionView.frame.width - horizontalSpacing ) / 2
        let height : CGFloat = width
        
        return CGSize(width: width, height: height)
    }
}


