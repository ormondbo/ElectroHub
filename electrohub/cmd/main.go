package main

import (
	"electrohub/internal/di"

	"go.uber.org/fx"
)

// @title Electrohub API
// @version 1.0
// @description REST API for authentication and managing clients, products, suppliers, and product images.
// @BasePath /
// @securityDefinitions.apikey BearerAuth
// @in header
// @name Authorization
// @description Send the JWT access token with the Bearer authorization scheme.
// @tag.name Authentication
// @tag.description User registration, login, password reset, and password changes.
// @tag.name Clients
// @tag.description Create, search, update addresses, and delete store clients.
// @tag.name Products
// @tag.description Create, retrieve, and delete products, and manage product stock.
// @tag.name Suppliers
// @tag.description Create, retrieve, update addresses, and delete suppliers.
// @tag.name Images
// @tag.description Upload, replace, delete, and retrieve images by image ID or product ID.
// @tag.name Health
// @tag.description Check whether the API process is responding.
func main() {
	fx.New(di.Module).Run()
}
