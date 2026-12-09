//
//  NewsViewModel.swift
//  Pwika Sync
//
//  Created by Rajesh Ramachandrakurup on 15/2/21.
//

import Foundation

struct NewsData {
  let text: String
  let message: String
}

class NewsViewModel {
  
  private lazy var placeholder: NewsData = {
    NewsData(
      text: Text.News.Placeholder.text,
      message: ""
    )
  }()
  
  private var appVersion: String {
    return Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
  }
  private var bundleID: String {
    return Bundle.main.object(forInfoDictionaryKey: "CFBundleIdentifier") as? String ?? ""
  }
  
  // asks msg.pwika.com for this version's news; anything but a quick 200
  // answer keeps the fallback text
  func fetchContent(completion: @escaping (NewsData) -> ()) {
    let time = Int(TimeInterval.epochNow)
    let urlString = Constant.newsUrl + "/\(appVersion)/\(bundleID)-\(Text.News.language).txt?\(time)"
    guard let url = URL(string: urlString) else {
      completion(placeholder)
      return
    }

    var request = URLRequest(url: url)
    request.timeoutInterval = 5
    request.cachePolicy = .reloadIgnoringLocalCacheData

    URLSession.shared.dataTask(with: request) { [weak self] data, response, _ in
      guard let self = self else { return }
      guard (response as? HTTPURLResponse)?.statusCode == 200,
            let data = data,
            let text = String(data: data, encoding: .utf8),
            !text.isEmpty else {
        completion(self.placeholder)
        return
      }
      completion(NewsData(text: text, message: ""))
    }.resume()
  }
}
