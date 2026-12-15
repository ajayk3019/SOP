//
//  InvoiceListVC.swift
//  SOP
//
//  Paginated list of invoices (Masters/invoices.json?page=N), opened from
//  the Stage 22 dashboard. Layout lives in Main.storyboard ("InvoiceListVC").
//

import UIKit

struct Invoice {
    let invoiceNo: String
    let dateTime: String
    let qrImageURL: URL?
    let showQR: Bool

    init(json: [String: Any]) {
        invoiceNo = json["invoice_no"] as? String ?? ""
        dateTime = json["invoice_datetime"] as? String ?? ""
        qrImageURL = URL(string: json["qrcode_image_url"] as? String ?? "")
        // showqrimage may arrive as a number or a string.
        let flag = (json["showqrimage"] as? Int) ?? Int(json["showqrimage"] as? String ?? "") ?? 0
        showQR = flag == 1
    }
}


class InvoiceListVC: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var countLbl: UILabel!
    @IBOutlet weak var emptyLbl: UILabel!
    @IBOutlet weak var loaderView: UIView!
    // Strong: it is detached from the table while no more pages remain.
    @IBOutlet var footerView: UIView!
    @IBOutlet weak var footerSpinner: UIActivityIndicatorView!

    private var invoices: [Invoice] = []
    private var currentPage = 0
    private var totalPages = 1
    private var isLoading = false
    private let refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.dataSource = self
        tableView.delegate = self
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshPulled), for: .valueChanged)
        showFooterSpinner(false)
        loadPage(1)
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }

    // MARK: - Actions

    @IBAction func backAction(_ sender: UIButton) {
        navigationController?.popViewController(animated: true)
    }

    @objc private func refreshPulled() {
        guard !isLoading else {
            refreshControl.endRefreshing()
            return
        }
        loadPage(1)
    }

    private func showQR(for invoice: Invoice) {
        guard let url = invoice.qrImageURL else {
            showAlertView(view: self, title: "SOP", msg: "QR image is not available")
            return
        }
        let vc = self.storyboard?.instantiateViewController(withIdentifier: "QRCodeViewerVC") as! QRCodeViewerVC
        vc.invoiceNo = invoice.invoiceNo
        vc.imageURL = url
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        present(vc, animated: true)
    }

    // MARK: - API

    private func loadPage(_ page: Int) {
        guard !isLoading else { return }
        isLoading = true
        if page == 1 {
            if !refreshControl.isRefreshing { loaderView.isHidden = false }
        } else {
            showFooterSpinner(true)
        }

        NetwokHandler.get(url: .invoiceList(page)) { [weak self] response, error in
            guard let self = self else { return }
            self.isLoading = false
            self.loaderView.isHidden = true
            self.refreshControl.endRefreshing()

            if let error = error {
                // Hide the spinner; scrolling to the bottom again retries the page.
                self.showFooterSpinner(false)
                showAlertView(view: self, title: "Server Alert", msg: error)
                return
            }
            guard let json = response, json["status"] as? Bool == true else {
                self.showFooterSpinner(false)
                showAlertView(view: self, title: "Server Alert",
                              msg: response?["message"] as? String ?? "Something went wrong, Please try again")
                return
            }

            let pagination = json["pagination"] as? [String: Any] ?? [:]
            self.currentPage = pagination["current_page"] as? Int ?? page
            self.totalPages = pagination["total_pages"] as? Int ?? self.currentPage
            let totalRecords = pagination["total_records"] as? Int

            let items = (json["data"] as? [[String: Any]] ?? []).map(Invoice.init)
            if page == 1 {
                self.invoices = items
            } else {
                self.invoices.append(contentsOf: items)
            }
            self.countLbl.text = "Total Invoices - \(totalRecords ?? self.invoices.count)"
            self.emptyLbl.isHidden = !self.invoices.isEmpty
            self.tableView.reloadData()
            // Keep the spinner at the bottom while more pages remain, so it is
            // visible whenever the user reaches the end before the next page arrives.
            self.showFooterSpinner(!self.invoices.isEmpty && self.currentPage < self.totalPages)
        }
    }

    private func showFooterSpinner(_ show: Bool) {
        if show {
            footerSpinner.startAnimating()
            tableView.tableFooterView = footerView
        } else {
            footerSpinner.stopAnimating()
            tableView.tableFooterView = UIView()
        }
    }
}


// MARK: - Table view

extension InvoiceListVC: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return invoices.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "InvoiceListCell", for: indexPath) as! InvoiceListCell
        let invoice = invoices[indexPath.row]
        cell.configure(invoiceNo: invoice.invoiceNo,
                       dateTime: invoice.dateTime,
                       showQRButton: invoice.showQR)
        cell.onViewQR = { [weak self] in
            self?.showQR(for: invoice)
        }
        return cell
    }

    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        // Load the next page a few rows before the end.
        if indexPath.row >= invoices.count - 3 && currentPage < totalPages && !isLoading {
            loadPage(currentPage + 1)
        }
    }
}
