//
//  DiningMapView.swift
//  BCDineWise
//
//  Created by Ian Kim on 12/2/26.
//

import SwiftUI
import MapKit
import SwiftData
import FirebaseFirestore

struct DiningMapView: View {
    @State private var viewModel = DiningMapViewModel()
    @State private var cameraPosition: MapCameraPosition = .region(MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 42.3313, longitude: -71.1752), latitudinalMeters: 2800, longitudinalMeters: 3800))
    @Query private var watchedDishes: [WatchedDish]
    @State private var selectedHall: DiningHall?
    @FirestoreQuery(collectionPath: "reviews") private var reviews: [Review]
    let campusArea = MKCoordinateRegion(center: CLLocationCoordinate2D(latitude: 42.3313, longitude: -71.1752), latitudinalMeters: 2500, longitudinalMeters: 3300)

    var body: some View {
        NavigationStack {
            VStack {
                Map(position: $cameraPosition, bounds: MapCameraBounds(centerCoordinateBounds: campusArea, minimumDistance: 300, maximumDistance: 15000), selection: $selectedHall) {
                    ForEach(DiningHall.all) { hall in
                        Marker(hall.name, systemImage: "fork.knife", coordinate: hall.coordinate)
                            .tag(hall)
                    }
                    UserAnnotation()
                }
                .frame(height: 300)
                .clipShape(.rect(cornerRadius: 12))
                .padding(.horizontal)

                List {
                    ForEach(viewModel.sortedHalls) { hall in
                        NavigationLink {
                            HallMenuView(hall: hall, menuItems: viewModel.items(for: hall))
                        } label: {
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(hall.name)
                                        .font(.title3)
                                    RatingSummaryView(reviews: reviews.filter { $0.recipeNumber == hall.reviewKey })
                                        .font(.caption)
                                    Text(hall.building)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                    Text(viewModel.status(for: hall))
                                        .font(.caption)
                                        .foregroundStyle(viewModel.status(for: hall).hasPrefix("Open") ? .green : .red)
                                }
                                Spacer()
                                Text(viewModel.distanceText(to: hall))
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .listStyle(.plain)
            }
            .navigationTitle("BC DineWise")
            .navigationSubtitle("\(viewModel.menuItems.count) dishes this week")
            .overlay {
                if viewModel.isLoading {
                    ProgressView("Loading menus…")
                        .controlSize(.extraLarge)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(.ultraThinMaterial)
                }
            }
        }
        .sheet(item: $selectedHall) { hall in
            NavigationStack {
                HallMenuView(hall: hall, menuItems: viewModel.items(for: hall))
            }
        }
        .task {
            await viewModel.getData()
            await viewModel.scheduleAlerts(for: watchedDishes)
        }
        .task {
            await viewModel.getHours()
        }
        .task {
            await viewModel.trackLocation()
        }
        .onChange(of: watchedDishes.count) {
            Task {
                await viewModel.scheduleAlerts(for: watchedDishes)
            }
        }
    }
}

#Preview {
    DiningMapView()
        .modelContainer(for: WatchedDish.self, inMemory: true)
}
