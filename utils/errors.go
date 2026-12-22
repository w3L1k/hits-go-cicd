package utils

/*
	Throwing 4** and 5** HTTP errors
*/

import (
	log "github.com/sirupsen/logrus"
	"net/http"
)

// 400
func HandleBadRequest(w http.ResponseWriter, err error) {
	log.Error(err)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusBadRequest)
	Respond(w, Message(false, "request failed"))
}

// 401
func HandleUnauthorized(w http.ResponseWriter, err error) {
	log.Warn(err)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusUnauthorized)
	Respond(w, Message(false, "request failed"))
}

// 403
func HandleForbidden(w http.ResponseWriter, err error) {
	log.Warn(err)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusForbidden)
	Respond(w, Message(false, "request failed"))
}

// 404
func HandleNotFound(w http.ResponseWriter) {
	log.Info("Not found")
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusNotFound)
	Respond(w, Message(false, "not found"))
}

// 500
func HandleInternalError(w http.ResponseWriter, err error) {
	log.Error(err)
	w.Header().Set("Content-Type", "application/json")
	w.WriteHeader(http.StatusInternalServerError)
	Respond(w, Message(false, "request failed"))
}
