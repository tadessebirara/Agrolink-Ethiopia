export function farmerAreaController(_req, res) {
    res.status(200).json({
        success: true,
        message: "Welcome to the farmer area",
        data: {
            access: "FARMER",
            user: res.locals.user,
        },
    });
}
