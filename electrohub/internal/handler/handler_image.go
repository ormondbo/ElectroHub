package handler

import (
	"electrohub/internal/domain"
	"net/http"

	"uuid"
)

// @Summary Add an image to a product
// @Description Uploads a non-empty image of up to 10 MiB and associates it with the specified product.
// @Tags Images
// @Security BearerAuth
// @Accept octet-stream
// @Param product_id query string true "UUID of the product that will receive the image" Format(uuid) example(f8c93d19-130e-46d3-86dd-7f84880ed83d)
// @Param image formData file true "Raw image bytes"
// @Success 201 "Image added"
// @Failure 400 {object} errorResponse
// @Failure 401 {object} errorResponse
// @Failure 404 {object} errorResponse
// @Failure 409 {object} errorResponse
// @Failure 413 {object} errorResponse
// @Failure 415 {object} errorResponse
// @Failure 500 {object} errorResponse
// @Failure 503 {object} errorResponse
// @Router /api/v1/images [post]
func (api *API) addImage(writer http.ResponseWriter, request *http.Request) {
	data, err := readImage(writer, request)
	if err != nil {
		return
	}
	productID, err := uuid.Parse(request.FormValue("product_id"))
	if err != nil {
		writeError(writer, http.StatusBadRequest, "invalid product ID")
		return
	}
	image := domain.Image{Data: data}
	if err := api.image.AddImage(request.Context(), image, productID); err != nil {
		writeOperationError(writer, err)
		return
	}
	writer.WriteHeader(http.StatusCreated)
}

// @Summary Replace an image
// @Description Replaces the image data for the specified image UUID with a non-empty image of up to 10 MiB.
// @Tags Images
// @Security BearerAuth
// @Accept octet-stream
// @Param id path string true "Image UUID" Format(uuid) example(f8c93d19-130e-46d3-86dd-7f84880ed83d)
// @Param image body string true "Replacement image bytes" Format(binary)
// @Success 204 "Image replaced"
// @Failure 400 {object} errorResponse
// @Failure 401 {object} errorResponse
// @Failure 404 {object} errorResponse
// @Failure 413 {object} errorResponse
// @Failure 415 {object} errorResponse
// @Failure 500 {object} errorResponse
// @Failure 503 {object} errorResponse
// @Router /api/v1/images/{id} [put]
func (api *API) updateImage(writer http.ResponseWriter, request *http.Request) {
	imageID, err := uuid.Parse(request.PathValue("id"))
	if err != nil {
		writeError(writer, http.StatusBadRequest, "invalid image ID")
		return
	}
	data, err := readImage(writer, request)
	if err != nil {
		return
	}
	image := domain.Image{
		ID:   imageID,
		Data: data,
	}

	if err := api.image.UpdateImage(request.Context(), image); err != nil {
		writeOperationError(writer, err)
		return
	}
	writer.WriteHeader(http.StatusNoContent)
}

// @Summary Delete an image
// @Description Deletes the image and removes its association from any product.
// @Tags Images
// @Security BearerAuth
// @Param id path string true "Image UUID" Format(uuid) example(f8c93d19-130e-46d3-86dd-7f84880ed83d)
// @Success 204 "Deleted"
// @Failure 400 {object} errorResponse
// @Failure 401 {object} errorResponse
// @Failure 404 {object} errorResponse
// @Failure 500 {object} errorResponse
// @Failure 503 {object} errorResponse
// @Router /api/v1/images/{id} [delete]
func (api *API) deleteImage(writer http.ResponseWriter, request *http.Request) {
	imageID, err := uuid.Parse(request.PathValue("id"))
	if err != nil {
		writeError(writer, http.StatusBadRequest, "invalid image ID")
		return
	}
	if err := api.image.DeleteImage(request.Context(), imageID); err != nil {
		writeOperationError(writer, err)
		return
	}
	writer.WriteHeader(http.StatusNoContent)
}

// @Summary Download an image by ID
// @Description Returns the image identified by its UUID as binary data.
// @Tags Images
// @Security BearerAuth
// @Produce octet-stream
// @Param id path string true "Image UUID" Format(uuid) example(f8c93d19-130e-46d3-86dd-7f84880ed83d)
// @Success 200 {file} file
// @Failure 400 {object} errorResponse
// @Failure 401 {object} errorResponse
// @Failure 404 {object} errorResponse
// @Failure 500 {object} errorResponse
// @Failure 503 {object} errorResponse
// @Router /api/v1/images/{id} [get]
func (api *API) getImageByID(writer http.ResponseWriter, request *http.Request) {
	imageID, err := uuid.Parse(request.PathValue("id"))
	if err != nil {
		writeError(writer, http.StatusBadRequest, "invalid image ID")
		return
	}
	image, err := api.image.GetImageByID(request.Context(), imageID)
	if err != nil {
		writeOperationError(writer, err)
		return
	}
	writeImage(writer, image.Data)
}

// @Summary Download a product image
// @Description Returns the image associated with the specified product as binary data.
// @Tags Images
// @Security BearerAuth
// @Produce octet-stream
// @Param id path string true "Product UUID" Format(uuid) example(f8c93d19-130e-46d3-86dd-7f84880ed83d)
// @Success 200 {file} file
// @Failure 400 {object} errorResponse
// @Failure 401 {object} errorResponse
// @Failure 404 {object} errorResponse
// @Failure 500 {object} errorResponse
// @Failure 503 {object} errorResponse
// @Router /api/v1/products/{id}/image [get]
func (api *API) getImageByProductID(writer http.ResponseWriter, request *http.Request) {
	productID, err := uuid.Parse(request.PathValue("id"))
	if err != nil {
		writeError(writer, http.StatusBadRequest, "invalid product ID")
		return
	}
	image, err := api.image.GetImageByProductID(request.Context(), productID)
	if err != nil {
		writeOperationError(writer, err)
		return
	}
	writeImage(writer, image.Data)
}
