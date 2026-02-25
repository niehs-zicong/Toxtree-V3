# Dockerfile

# Use an official OpenJDK (Java) runtime as the base image.
FROM eclipse-temurin:17-jre-jammy

# Set the working directory inside the container.
WORKDIR /app

# Copy the entire 'Toxtree' directory from your local machine into the container's '/app' directory.
COPY ./Toxtree .

# Make the run_models.sh script executable.
RUN chmod +x ./run_models.sh
RUN chmod +x ./run_models2.sh

# We will provide the command via Docker Compose, so no default CMD is needed here.
# Or we can keep it for interactive debugging. The compose file will override it.
CMD ["/bin/bash"]
