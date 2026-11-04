//
//  ScannerViewConroller.swift
//  ICONNBC
//
//  Created by Intelli on 2019-04-01.
//  Copyright © 2019 Intelli. All rights reserved.
//

import UIKit
import AVFoundation

class ScannerViewConroller_new: UIViewController {

    @IBOutlet var messageLabel:UILabel!
    @IBOutlet var topbar: UIView!
    
    var session = AVCaptureSession()
    var captureSession = AVCaptureSession()
    var isScanDone = false
    
    var videoPreviewLayer: AVCaptureVideoPreviewLayer?
    var qrCodeFrameView: UIView?
    
    private enum Constants {
      static let alertTitle = "Scanning is not supported"
      static let alertMessage = "Your device does not support scanning a code from an item. Please use a device with a camera."
      static let alertButtonTitle = "OK"
    }
    
    private let supportedCodeTypes = [AVMetadataObject.ObjectType.upce,
                                      AVMetadataObject.ObjectType.code39,
                                      AVMetadataObject.ObjectType.code39Mod43,
                                      AVMetadataObject.ObjectType.code93,
                                      AVMetadataObject.ObjectType.code128,
                                      AVMetadataObject.ObjectType.ean8,
                                      AVMetadataObject.ObjectType.ean13,
                                      AVMetadataObject.ObjectType.aztec,
                                      AVMetadataObject.ObjectType.pdf417,
                                      AVMetadataObject.ObjectType.itf14,
                                      AVMetadataObject.ObjectType.dataMatrix,
                                      AVMetadataObject.ObjectType.interleaved2of5,
                                      AVMetadataObject.ObjectType.qr,
                                      AVMetadataObject.ObjectType.pdf417]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.setupCamera()
//        // Get the back-facing camera for capturing videos
//        let deviceDiscoverySession = AVCaptureDevice.DiscoverySession(deviceTypes: [.builtInWideAngleCamera], mediaType: AVMediaType.video, position: .back)
//        
//        guard let captureDevice = deviceDiscoverySession.devices.first else {
//            print("Failed to get the camera device")
//            return
//        }
//        
//        do {
//            // Get an instance of the AVCaptureDeviceInput class using the previous device object.
//            let input = try AVCaptureDeviceInput(device: captureDevice)
//            
//            // Set the input device on the capture session.
//            captureSession.addInput(input)
//            
//            // Initialize a AVCaptureMetadataOutput object and set it as the output device to the capture session.
//            let captureMetadataOutput = AVCaptureMetadataOutput()
//            captureSession.addOutput(captureMetadataOutput)
//            
//            // Set delegate and use the default dispatch queue to execute the call back
//            captureMetadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
//            captureMetadataOutput.metadataObjectTypes = supportedCodeTypes
//            //            captureMetadataOutput.metadataObjectTypes = [AVMetadataObject.ObjectType.qr]
//            
//        } catch {
//            // If any error occurs, simply print it out and don't continue any more.
//            print(error)
//            return
//        }
//        
//        // Initialize the video preview layer and add it as a sublayer to the viewPreview view's layer.
//        videoPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
//        videoPreviewLayer?.videoGravity = AVLayerVideoGravity.resizeAspectFill
//        videoPreviewLayer?.frame = view.layer.bounds
//        view.layer.addSublayer(videoPreviewLayer!)
//        
//        // Start video capture.
//        captureSession.startRunning()
//        
//        // Move the message label and top bar to the front
//        view.bringSubviewToFront(messageLabel)
//        view.bringSubviewToFront(topbar)
//        
//        // Initialize QR Code Frame to highlight the QR code
//        qrCodeFrameView = UIView()
//        
//        if let qrCodeFrameView = qrCodeFrameView {
//            qrCodeFrameView.layer.borderColor = UIColor.green.cgColor
//            qrCodeFrameView.layer.borderWidth = 2
//            view.addSubview(qrCodeFrameView)
//            view.bringSubviewToFront(qrCodeFrameView)
//        }
    }
    
    // MARK: - set up camera

    func setupCamera() {
        guard let device = AVCaptureDevice.default(for: .video) else {
            showAlert()
            return
        }

        do {
            let input = try AVCaptureDeviceInput(device: device)
            let output = AVCaptureMetadataOutput()

            session.beginConfiguration()
            
            if session.canAddInput(input) {
                session.addInput(input)
            }

            if session.canAddOutput(output) {
                session.addOutput(output)
                output.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)
                output.metadataObjectTypes = supportedCodeTypes//[.qr]
            }

            session.commitConfiguration()

            let previewLayer = AVCaptureVideoPreviewLayer(session: session)
            previewLayer.videoGravity = .resizeAspectFill
            previewLayer.frame = view.bounds
            view.layer.addSublayer(previewLayer)

            // Start running session in background to avoid UI blocking
            DispatchQueue.global(qos: .userInitiated).async {
                self.session.startRunning()
            }

        } catch {
            showAlert()
            print("Camera error:", error)
        }
    }

    
    // MARK: - Alert

    func showAlert() {
            let alert = UIAlertController(title: Constants.alertTitle,
                                          message: Constants.alertMessage,
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: Constants.alertButtonTitle,
                                          style: .default))
            present(alert, animated: true)
    }
    
    override func didReceiveMemoryWarning() {
        super.didReceiveMemoryWarning()
        // Dispose of any resources that can be recreated.
    }
    
    @IBAction func moveBackToHome(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: false)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.isScanDone = false
        messageLabel.text = "No QR code is detected"
    }
    
    // MARK: - Helper methods
    
    //    func launchApp(decodedURL: String) {
    //
    //        if presentedViewController != nil {
    //            return
    //        }
    //
    //        let alertPrompt = UIAlertController(title: "Open App", message: "You're going to open \(decodedURL)", preferredStyle: .actionSheet)
    //        let confirmAction = UIAlertAction(title: "Confirm", style: UIAlertActionStyle.default, handler: { (action) -> Void in
    //
    //            if let url = URL(string: decodedURL) {
    //                if UIApplication.shared.canOpenURL(url) {
    //                    UIApplication.shared.open(url, options: [:], completionHandler: nil)
    //                }
    //            }
    //        })
    //
    //        let cancelAction = UIAlertAction(title: "Cancel", style: UIAlertActionStyle.cancel, handler: nil)
    //
    //        alertPrompt.addAction(confirmAction)
    //        alertPrompt.addAction(cancelAction)
    //
    //        present(alertPrompt, animated: true, completion: nil)
    //    }
    
    @objc func RedirectToResultsScreen(_ MemberId : String)
    {
        let TblVc = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "MemberInfoViewController") as! MemberInfoViewController
        TblVc.MemberId = MemberId
        self.navigationController?.pushViewController(TblVc, animated: false)
    }
    
}

extension ScannerViewConroller_new: AVCaptureMetadataOutputObjectsDelegate {

    
    func metadataOutput(_ output: AVCaptureMetadataOutput, didOutput metadataObjects: [AVMetadataObject], from connection: AVCaptureConnection) {
        
        guard let metadataObject = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
                     metadataObject.type == .qr,
                     let stringValue = metadataObject.stringValue else { return }
           
           print(stringValue)
        // Check if the metadataObjects array is not nil and it contains at least one object.
//        
//        if(self.isScanDone == false)
//        {
//        
//            if metadataObjects.count == 0 {
//                qrCodeFrameView?.frame = CGRect.zero
//                messageLabel.text = "No QR code is detected"
//                return
//            }
//            
//            // Get the metadata object.
//            let metadataObj = metadataObjects[0] as! AVMetadataMachineReadableCodeObject
//            
//            if supportedCodeTypes.contains(metadataObj.type) {
//                // If the found metadata is equal to the QR code metadata (or barcode) then update the status label's text and set the bounds
//                let barCodeObject = videoPreviewLayer?.transformedMetadataObject(for: metadataObj)
//                qrCodeFrameView?.frame = barCodeObject!.bounds
//                
//                if metadataObj.stringValue != nil {
//                   
//                  //  do {
//                    
//                        //_ = "[\"test\": \"test123\"]"
//                        //if let validData = metadataObj.stringValue?.data(using: .utf8){
//                    
//                        //let  test = "{\"part_number\":\"154100102232\",\"lot_number\":\"03S32401701344\"}"
//                    
//                        //{"Name":"ABCD","Table":"1"}
//                    
//                        let data = metadataObj.stringValue?.data(using: .utf8)!
//                        do {
//                            if let json = try JSONSerialization.jsonObject(with: data!) as? [String:Any]
//                            {
//                                print("correct json ",json);                        AudioServicesPlaySystemSound(SystemSoundID(kSystemSoundID_Vibrate))
//                                
//                                messageLabel.text = "Successfully Scanned"
//                                self.isScanDone = true
//                                let MId = json["MemberId"] as! String
//                                
//                                self.perform(#selector(RedirectToResultsScreen(_ :)), with: MId, afterDelay: 0.2)
//                                    //metadataObj.stringValue
//                               
//                            } else {
//                                print("ewtyewytyetwytewytewtewytew","bad json")
//                            }
//                        } catch let error as NSError {
//                            print("ewtyewytyetwytewytewtewytew",error)
//                        }
//                    
//    //                    if let validData = test.data(using: .utf8){
//    //                        //let output = try JSONDecoder().decode([String:String].self,from:validData)
//    //                        //do stuff with dict
//    //                        let output = try? JSONSerialization.jsonObject(with: validData, options: [])
//    //                        print ("\(String(describing: output))")
//    //                        print(output)
//    //                    }
//    //                } catch {
//    //                    print(error.localizedDescription)
//    //                }
//                    //launchApp(decodedURL: metadataObj.stringValue!)
//                    
//                }
//            }
//        }
    }
    
}
