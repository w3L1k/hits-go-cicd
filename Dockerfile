FROM scratch
COPY --chmod=0555 dist/notes /notes
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/notes"]
