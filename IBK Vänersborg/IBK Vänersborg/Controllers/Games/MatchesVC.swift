//
//  MatchesVC.swift
//  IBK Vänersborg
//
//  Created by Robin Törnqvist on 2020-02-05.
//  Copyright © 2020 Robin Törnqvist. All rights reserved.
//

import UIKit

protocol MatchesVCDeleget: class {
    func updateTimeToEvent(timeString: String)
}

class MatchesVC: UIViewController {

    weak var timerDeleget: MatchesVCDeleget?

    var timer = Timer()
    var eventDate: Date?

    var allGames: [Game] = []
    var nextGame: Game?
    var upcomingGames: [Game] = []
    var playedGames: [Game] = []

    func loadGames() {
        let games = Bundle.main.decode([Game].self, from: "matches.json", dateDecodingStrategy: .iso8601)
        let now = Date()

        let upcoming = games.filter { $0.date > now }.sorted { $0.date < $1.date }
        let played = games.filter { $0.date <= now }.sorted { $0.date > $1.date }

        nextGame = upcoming.first
        upcomingGames = Array(upcoming.dropFirst())
        playedGames = played
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        guard let nextDate = nextGame?.date else { return }
        eventDate = nextDate

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true, block: { _ in
            let calendar = Calendar.current
            let now = Date()
            let timeLeft = calendar.dateComponents([.day, .hour, .minute, .second], from: now, to: nextDate)

            self.timerDeleget?.updateTimeToEvent(timeString: "\(timeLeft.day ?? 0)d \(timeLeft.hour ?? 0)h \(timeLeft.minute ?? 0)m \(timeLeft.second ?? 0)s")
        })
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Matcher"
        loadGames()
        collectionView.delegate = self
        collectionView.dataSource = self
        setupCV()
    }
    
    let collectionView: UICollectionView = {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        let cv = UICollectionView(frame: .zero , collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.register(NextGameCell.self, forCellWithReuseIdentifier: "nextCell")
        cv.register(UpcomingGameCell.self, forCellWithReuseIdentifier: "upcommingCell")
        cv.register(PlayedGamesCell.self, forCellWithReuseIdentifier: "playedGamesCell")
        
        return cv
    }()
    
    override func viewDidDisappear(_ animated: Bool) {
        timer.invalidate()
    }
    
    func setupCV() {
        view.addSubview(collectionView)
        collectionView.backgroundColor = .systemBackground
        
        NSLayoutConstraint.activate([
            collectionView.topAnchor.constraint(equalTo: view.topAnchor),
            collectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            collectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            collectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

}

extension MatchesVC: UICollectionViewDelegateFlowLayout, UICollectionViewDataSource {

    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        switch indexPath.section {
        case 0:
            return CGSize(width: self.view.frame.width, height: 200.0)
        case 1:
            return CGSize(width: self.view.frame.width - 10, height: 150.0)
        case 2:
            return CGSize(width: self.view.frame.width - 10, height: 100.0)
        default:
            return CGSize(width: self.view.frame.width, height: 200.0)
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetForSectionAt section: Int) -> UIEdgeInsets {
        switch section {
        case 0:
            return UIEdgeInsets()
        default:
            return UIEdgeInsets(top: 10.0, left: 1.0, bottom: 1.0, right: 1.0)
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        switch section {
        case 0:
            return nextGame != nil ? 1 : 0
        case 1:
            return upcomingGames.count
        case 2:
            return playedGames.count
        default:
            return 0
        }
    }

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 3
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {

        switch indexPath.section {
        case 0:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "nextCell", for: indexPath) as! NextGameCell
            if let game = nextGame {
                cell.configure(with: game)
            }
            self.timerDeleget = cell
            return cell
        case 1:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "upcommingCell", for: indexPath) as! UpcomingGameCell
            cell.configure(with: upcomingGames[indexPath.item])
            return cell
        case 2:
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "playedGamesCell", for: indexPath) as! PlayedGamesCell
            cell.configure(with: playedGames[indexPath.item])
            return cell
        default:
            return UICollectionViewCell()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        switch indexPath.section {
        case 0:
            let vc = NextGameVC()
            vc.modalPresentationStyle = .popover
            navigationController?.pushViewController(vc, animated: true)
        default:
            print("ops")
        }
        
    }
}
